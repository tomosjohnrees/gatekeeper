module V1
  module User
    class CheckStatusController < ApplicationController
      def create
        check_status_request = CheckStatusRequest.new(params.permit(:idfa, :rooted_device))
        raise InvalidRequest.new(check_status_request.details) unless check_status_request.valid?

        render json: { ban_status: "not_banned" }
      end
    end
  end
end
