require "test_helper"

class AppointmentWorkflowTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:practitioner)
    @account = accounts(:one)
    @patient = patients(:one)
    @service_type = service_types(:one)

    sign_in(@user)
  end

  test "practitioner can create appointment" do
    assert_difference "Appointment.count", 1 do
      post appointments_path, params: {
        appointment: {
          patient_id: @patient.id,
          service_type_id: @service_type.id,
          user_id: @user.id,
          starts_at: 10.days.from_now,
          ends_at: 10.days.from_now + 1.hour
        }
      }
    end

    assert_response :redirect
    follow_redirect!
    assert_response :success
  end

  test "practitioner can view appointment" do
    appointment = appointments(:one)
    get appointment_path(appointment)
    assert_response :success
  end

  test "practitioner can update appointment" do
    appointment = appointments(:one)
    new_notes = "Updated internal notes"

    patch appointment_path(appointment), params: {
      appointment: { internal_notes: new_notes }
    }

    assert_redirected_to appointment_path(appointment)
    appointment.reload
    assert_equal new_notes, appointment.internal_notes
  end

  test "practitioner can confirm appointment" do
    appointment = appointments(:scheduled)
    post confirm_appointment_path(appointment)

    assert_redirected_to appointment_path(appointment)
    appointment.reload
    assert_equal "confirmed", appointment.status
  end

  test "practitioner can cancel appointment" do
    appointment = appointments(:scheduled)
    post cancel_appointment_path(appointment), params: {
      cancellation_reason: "Patient requested reschedule"
    }

    assert_redirected_to appointments_path
    appointment.reload
    assert_equal "cancelled", appointment.status
    assert_equal "Patient requested reschedule", appointment.cancellation_reason
  end

  test "appointment workflow from creation to completion" do
    # Create appointment
    post appointments_path, params: {
      appointment: {
        patient_id: @patient.id,
        service_type_id: @service_type.id,
        user_id: @user.id,
        starts_at: 15.days.from_now,
        ends_at: 15.days.from_now + 1.hour
      }
    }
    assert_response :redirect
    # Extract appointment ID from redirect path
    appointment_id = response.location.split("/").last
    appointment = Appointment.find(appointment_id)
    assert_equal "scheduled", appointment.status

    # Confirm
    post confirm_appointment_path(appointment)
    appointment.reload
    assert_equal "confirmed", appointment.status

    # Start
    post start_appointment_path(appointment)
    appointment.reload
    assert_equal "in_progress", appointment.status

    # Complete
    post complete_appointment_path(appointment)
    appointment.reload
    assert_equal "completed", appointment.status
  end

  private

  def sign_in(user)
    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }
  end
end
