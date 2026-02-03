class UpdateChiropracticTerminology < ActiveRecord::Migration[8.1]
  def up
    # Map old service type categories to new chiropractic categories
    execute "UPDATE service_types SET category = 'adjustment' WHERE category = 'standard'"
    execute "UPDATE service_types SET category = 'initial_exam' WHERE category = 'intake'"

    # Mental health licenses → Other (for any existing data)
    execute "UPDATE memberships SET license_type = 'Other' WHERE license_type IN ('LCSW','LMFT','LPC','LPCC','PhD','PsyD','LMHC','LCPC','LSW','MSW')"
  end

  def down
    # Reverse the mappings
    execute "UPDATE service_types SET category = 'standard' WHERE category = 'adjustment'"
    execute "UPDATE service_types SET category = 'intake' WHERE category = 'initial_exam'"
  end
end
