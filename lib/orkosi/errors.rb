# frozen_string_literal: true

module Orkosi
  # The API answered with a status outside 2xx, or the call could not be made.
  class Error < StandardError
    # The HTTP status, 0 when no answer arrived.
    attr_reader :status
    # The stable machine code of the API, for example NOT_FOUND or VALIDATION_ERROR.
    attr_reader :code
    # The parsed answer, as the API sent it (the text when it was not JSON).
    attr_reader :body
    # The X-Request-Id of the answer, to quote when asking for support.
    attr_reader :request_id

    def initialize(message = nil, status: 0, code: nil, body: nil, request_id: nil)
      super(message)
      @status = status
      @code = code
      @body = body
      @request_id = request_id
    end
  end

  # No answer arrived: the network failed or the request ran past its timeout. The failure itself is in #cause.
  class ConnectionError < Error
    def initialize(message = nil)
      super(message, status: 0, code: "CONNECTION_ERROR")
    end
  end
end
