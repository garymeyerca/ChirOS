class NoteAmendmentsController < ApplicationController
  before_action :set_clinical_note

  def new
    @amendment = @clinical_note.amendments.build
    authorize @amendment
  end

  def create
    @amendment = @clinical_note.add_amendment(
      content: amendment_params[:content],
      reason: amendment_params[:reason_for_amendment],
      author: Current.user
    )
    authorize @amendment

    if @amendment.persisted?
      redirect_to appointment_clinical_note_path(@clinical_note.appointment, @clinical_note),
        notice: "Amendment added successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_clinical_note
    @clinical_note = current_account.clinical_notes.find(params[:clinical_note_id])
  end

  def amendment_params
    params.require(:note_amendment).permit(:content, :reason_for_amendment)
  end
end
