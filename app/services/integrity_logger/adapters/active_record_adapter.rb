module IntegrityLogger
  module Adapters
    class ActiveRecordAdapter
      def self.call(payload)
        IntegrityLog.create!(payload)
      end
    end
  end
end
