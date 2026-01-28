class ClinicalNotesController < ApplicationController
  before_action :set_appointment
  before_action :set_clinical_note, only: [:show, :edit, :update, :finalize]

  def show
    authorize @clinical_note
  end

  def new
    @clinical_note = @appointment.build_clinical_note(author: Current.user, account: current_account)
    authorize @clinical_note
  end

  def create
    @clinical_note = @appointment.build_clinical_note(clinical_note_params)
    @clinical_note.author = Current.user
    @clinical_note.account = current_account
    authorize @clinical_note

    if @clinical_note.save
      AuditLog.log(action: "clinical_note.created", resource: @clinical_note)
      redirect_to appointment_clinical_note_path(@appointment, @clinical_note), notice: "Note saved as draft."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @clinical_note

    if @clinical_note.finalized?
      redirect_to appointment_clinical_note_path(@appointment, @clinical_note),
        alert: "Finalized notes cannot be edited. Use amendments instead."
    end
  end

  def update
    authorize @clinical_note

    if @clinical_note.finalized?
      redirect_to appointment_clinical_note_path(@appointment, @clinical_note),
        alert: "Finalized notes cannot be edited. Use amendments instead."
      return
    end

    if @clinical_note.update(clinical_note_params)
      AuditLog.log(action: "clinical_note.updated", resource: @clinical_note)
      redirect_to appointment_clinical_note_path(@appointment, @clinical_note), notice: "Note updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def finalize
    authorize @clinical_note

    @clinical_note.finalize!
    redirect_to appointment_clinical_note_path(@appointment, @clinical_note), notice: "Note finalized."
  rescue AASM::InvalidTransition
    redirect_to appointment_clinical_note_path(@appointment, @clinical_note), alert: "Note is already finalized."
  end

  private

  def set_appointment
    @appointment = current_account.appointments.find(params[:appointment_id])
  end

  def set_clinical_note
    @clinical_note = @appointment.clinical_note
  end

  def clinical_note_params
    params.require(:clinical_note).permit(:content, :diagnosis_codes, :treatment_plan, :risk_assessment)
  end
end
