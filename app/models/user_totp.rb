# TOTP second factor; secrets are encrypted by the auth service and are never
# decrypted here.
class UserTotp < ApplicationRecord
  belongs_to :user

  def confirmed?
    confirmed_at.present?
  end
end
