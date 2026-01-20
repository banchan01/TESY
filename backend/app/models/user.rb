class User < ApplicationRecord
    has_secure_password
    has_many :quiz_contents, dependent: :destroy

    before_save :generate_auth_code, if: -> { !is_verified }
    private

    def generate_auth_code
        self.auth_code = SecureRandom.hex(3)
    end
end
