# frozen_string_literal: true

require_relative "orkosi/version"
require_relative "orkosi/errors"
require_relative "orkosi/transport"
require_relative "orkosi/client"

# The official Ruby library for the Orkosi API (https://orkosi.com).
#
#   orkosi = Orkosi.new            # reads ORKOSI_API_KEY
#   orkosi.account.me["data"]
module Orkosi
  # A client. Orkosi.new("ak_...") is Orkosi::Client.new("ak_..."), and takes the same options.
  def self.new(*args, **options)
    Client.new(*args, **options)
  end
end
