class AddOnboardingToAccounts < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts, :onboarding_completed_at, :datetime
    add_column :accounts, :onboarding_step, :string, default: "welcome"
    add_column :accounts, :jurisdiction, :string
    add_column :accounts, :compliance_profile, :string
  end
end
