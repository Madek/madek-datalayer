class AddUserTotps < ActiveRecord::Migration[7.2]
  include Madek::MigrationHelper

  # TOTP second factor (RFC 6238) for password sign-in in the auth service.
  # The secret must be readable to verify codes, so it is stored encrypted
  # (AES-GCM, key from the deploy configuration, not from the database).
  def up
    create_table :user_totps, id: :uuid do |t|
      t.uuid :user_id, null: false
      t.text :secret_encrypted, null: false
      t.column :confirmed_at, 'timestamp with time zone'
      t.bigint :last_used_step
      t.integer :failed_attempts, null: false, default: 0
      t.column :locked_until, 'timestamp with time zone'
    end
    add_auto_timestamps :user_totps
    add_index :user_totps, :user_id, unique: true
    add_foreign_key :user_totps, :users, on_delete: :cascade

    execute <<-SQL.strip_heredoc
      CREATE TRIGGER user_totps_audit_change
      AFTER INSERT OR DELETE OR UPDATE ON user_totps
      FOR EACH ROW EXECUTE FUNCTION audit_change();
    SQL
  end

  def down
    drop_table :user_totps
  end
end
