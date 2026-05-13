class Eligibility
  module Rules
    module RootedDevice
      def self.call(context)
        Result.new(passed: context.not_rooted?, metadata: { rooted_device: context.rooted? })
      end
    end
  end
end
