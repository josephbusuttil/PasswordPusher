# frozen_string_literal: true

# Retain the existing instance key when upgrading: changing it makes stored
# pushes unreadable. Provision unique keys for new instances outside Git.
key = ENV.fetch('PWPUSH_MASTER_KEY')
unless key.match?(/\A[0-9a-f]{64}\z/i)
  raise ArgumentError, 'PWPUSH_MASTER_KEY must be a 64-character hexadecimal key'
end
Lockbox.master_key = key
