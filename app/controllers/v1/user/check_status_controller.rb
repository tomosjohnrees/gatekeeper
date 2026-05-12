module V1
  module User
    class CheckStatusController < ApplicationController
      def create
        render json: { ban_status: "not_banned" }
      end
    end
  end
end
