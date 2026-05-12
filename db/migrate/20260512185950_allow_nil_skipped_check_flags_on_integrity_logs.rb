class AllowNilSkippedCheckFlagsOnIntegrityLogs < ActiveRecord::Migration[8.1]
  def change
    change_column_null :integrity_logs, :rooted_device, true
    change_column_default :integrity_logs, :rooted_device, from: false, to: nil

    change_column_null :integrity_logs, :proxy, true
    change_column_default :integrity_logs, :proxy, from: false, to: nil

    change_column_null :integrity_logs, :vpn, true
    change_column_default :integrity_logs, :vpn, from: false, to: nil
  end
end
