class AddOptinQuixotMigrationToCommunicationWebsites < ActiveRecord::Migration[8.1]
  def change
    add_column :communication_websites, :optin_quixot_migration, :boolean
  end
end
