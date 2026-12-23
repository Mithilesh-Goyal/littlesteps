# Medical history is stored encrypted. In production set all three env vars
# (generate with `bin/rails db:encryption:init`); in dev/test keys derive from secret_key_base.
gen = ActiveSupport::KeyGenerator.new(Rails.application.secret_key_base.to_s, hash_digest_class: OpenSSL::Digest::SHA256)
Rails.application.config.active_record.encryption.primary_key = ENV.fetch("AR_ENCRYPTION_PRIMARY_KEY") { gen.generate_key("ar-primary", 32).unpack1("H*") }
Rails.application.config.active_record.encryption.deterministic_key = ENV.fetch("AR_ENCRYPTION_DETERMINISTIC_KEY") { gen.generate_key("ar-det", 32).unpack1("H*") }
Rails.application.config.active_record.encryption.key_derivation_salt = ENV.fetch("AR_ENCRYPTION_KEY_DERIVATION_SALT") { gen.generate_key("ar-salt", 32).unpack1("H*") }
