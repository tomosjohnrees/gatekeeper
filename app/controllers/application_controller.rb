class ApplicationController < ActionController::API
  class InvalidRequest < StandardError
    attr_reader :details

    def initialize(details)
      @details = details
      super("invalid_request")
    end
  end

  rescue_from InvalidRequest do |error|
    render json: { error: "invalid_request", details: error.details }, status: :unprocessable_content
  end
end
