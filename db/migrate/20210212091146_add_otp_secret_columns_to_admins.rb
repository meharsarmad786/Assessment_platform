class AddOtpSecretColumnsToAdmins < ActiveRecord::Migration[6.0]
  def change
    add_column :admins, :otp_secret, :string
    add_column :admins, :last_otp_at, :integer
  end
end
