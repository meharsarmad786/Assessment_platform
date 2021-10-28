class RemoveOtpEnabledFromUsers < ActiveRecord::Migration[6.1]
  def up
    remove_column :users, :otp_enabled
  end

  def down
    add_column :users, :otp_enabled, :boolean, default: false, null: false
    User.find_each do |u|
      if u.owner_of.present? || u.viewable_organisation.present?
        u.update(otp_enabled: true)
      end
    end
  end
end
