class InvoicesController < ApplicationController
  before_action :set_invoice, only: [:show, :edit, :update, :destroy, :finalize_invoice, :void_invoice]

  def index
    @invoices = current_account.invoices.includes(:patient).order(created_at: :desc)
    authorize Invoice

    @invoices = @invoices.where(status: params[:status]) if params[:status].present?
  end

  def show
    authorize @invoice
    @payments = @invoice.payments.order(created_at: :desc)
  end

  def new
    @invoice = current_account.invoices.build
    @invoice.patient_id = params[:patient_id] if params[:patient_id]
    @invoice.appointment_id = params[:appointment_id] if params[:appointment_id]
    authorize @invoice

    if @invoice.appointment
      @invoice.subtotal_cents = @invoice.appointment.service_type.default_rate_cents
    end
  end

  def create
    @invoice = current_account.invoices.build(invoice_params)
    authorize @invoice

    if @invoice.save
      AuditLog.log(action: "invoice.created", resource: @invoice)
      redirect_to @invoice, notice: "Invoice created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @invoice

    unless @invoice.draft?
      redirect_to @invoice, alert: "Only draft invoices can be edited."
    end
  end

  def update
    authorize @invoice

    unless @invoice.draft?
      redirect_to @invoice, alert: "Only draft invoices can be edited."
      return
    end

    if @invoice.update(invoice_params)
      AuditLog.log(action: "invoice.updated", resource: @invoice)
      redirect_to @invoice, notice: "Invoice updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @invoice
    @invoice.soft_delete!
    AuditLog.log(action: "invoice.deleted", resource: @invoice)
    redirect_to invoices_path, notice: "Invoice deleted successfully."
  end

  def finalize_invoice
    authorize @invoice
    @invoice.finalize_invoice!
    redirect_to @invoice, notice: "Invoice finalized and sent."
  rescue AASM::InvalidTransition
    redirect_to @invoice, alert: "Invoice cannot be finalized."
  end

  def void_invoice
    authorize @invoice
    @invoice.void_invoice!
    redirect_to @invoice, notice: "Invoice voided."
  rescue AASM::InvalidTransition
    redirect_to @invoice, alert: "Invoice cannot be voided."
  end

  private

  def set_invoice
    @invoice = current_account.invoices.find(params[:id])
  end

  def invoice_params
    params.require(:invoice).permit(:patient_id, :appointment_id, :subtotal_cents, :tax_cents)
  end
end
