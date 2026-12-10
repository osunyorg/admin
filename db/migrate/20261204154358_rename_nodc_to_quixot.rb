class RenameNodcToQuixot < ActiveRecord::Migration[8.1]
  def change
    rename_column :communication_websites, :nodc_access_key_id, :quixot_access_key_id
    rename_column :communication_websites, :nodc_secret_access_key, :quixot_secret_access_key
    rename_column :communication_websites, :nodc_identifier, :quixot_identifier
  end
end
