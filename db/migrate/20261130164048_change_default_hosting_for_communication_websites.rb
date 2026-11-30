class ChangeDefaultHostingForCommunicationWebsites < ActiveRecord::Migration[8.1]
  def change
    change_column_default :communication_websites, :hosting, from: 1, to: 5
  end
end
