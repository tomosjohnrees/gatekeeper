module V1
  module User
    class CheckStatusController < ApplicationController
      def create
        context = Eligibility::Context.new(
          idfa: params[:idfa],
          rooted_device: params[:rooted_device],
          ip: request.remote_ip,
          country: request.headers["CF-IPCountry"]
        )

        raise InvalidRequest.new(context.details) unless context.valid?

        render json: { ban_status: ::User::StatusCheck.call(context: context) }
      end
    end
  end
end
