class CreateOnboardingSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :onboarding_steps, id: :uuid do |t|
      t.references :account, null: false, foreign_key: true, type: :uuid
      t.string :step_key, null: false
      t.string :status, default: "pending", null: false
      t.datetime :completed_at
      t.jsonb :metadata, default: {}, null: false

      t.timestamps
    end

    add_index :onboarding_steps, [:account_id, :step_key], unique: true
    add_index :onboarding_steps, :status
  end
end
