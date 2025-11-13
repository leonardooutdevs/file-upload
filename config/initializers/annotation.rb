# frozen_string_literal: true

# Monkey patch to fix "uninitialized constant Fixnum/Bignum" errors
# with older annotate gem versions on Ruby >= 2.4
# Fixnum and Bignum were unified into Integer in Ruby 2.4+

# rubocop:disable Lint/UnifiedInteger
Fixnum = Integer unless defined?(Fixnum)
Bignum = Integer unless defined?(Bignum)
# rubocop:enable Lint/UnifiedInteger
