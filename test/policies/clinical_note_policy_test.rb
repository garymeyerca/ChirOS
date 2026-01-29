require "test_helper"

class ClinicalNotePolicyTest < ActiveSupport::TestCase
  def setup
    @account = accounts(:one)
    @clinical_note = clinical_notes(:draft)
    @finalized_note = clinical_notes(:finalized)
    Current.account = @account
  end

  def teardown
    Current.account = nil
  end

  test "show? returns true for users who can access PHI" do
    practitioner = users(:practitioner)
    policy = ClinicalNotePolicy.new(practitioner, @clinical_note)
    assert policy.show?
  end

  test "show? returns false for staff without PHI access" do
    staff = users(:staff)
    policy = ClinicalNotePolicy.new(staff, @clinical_note)
    assert_not policy.show?
  end

  test "create? returns true for practitioners" do
    practitioner = users(:practitioner)
    policy = ClinicalNotePolicy.new(practitioner, ClinicalNote)
    assert policy.create?
  end

  test "update? returns true for draft notes" do
    practitioner = users(:practitioner)
    policy = ClinicalNotePolicy.new(practitioner, @clinical_note)
    assert policy.update?
  end

  test "update? returns false for finalized notes" do
    practitioner = users(:practitioner)
    policy = ClinicalNotePolicy.new(practitioner, @finalized_note)
    assert_not policy.update?
  end

  test "finalize? returns true for draft notes" do
    practitioner = users(:practitioner)
    policy = ClinicalNotePolicy.new(practitioner, @clinical_note)
    assert policy.finalize?
  end

  test "finalize? returns false for already finalized notes" do
    practitioner = users(:practitioner)
    policy = ClinicalNotePolicy.new(practitioner, @finalized_note)
    assert_not policy.finalize?
  end
end
