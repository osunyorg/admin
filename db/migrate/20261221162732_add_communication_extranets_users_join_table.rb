class AddCommunicationExtranetsUsersJoinTable < ActiveRecord::Migration[8.1]
  def change
    create_join_table :communication_extranets, :users, column_options: {type: :uuid} do |t|
      t.index [:communication_extranet_id, :user_id], name: 'extranet_user'
    end
  end
end
