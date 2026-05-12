module Checks
  Context = Data.define(:idfa, :rooted_device, :ip, :country) do
    def rooted? = rooted_device
    def not_rooted? = rooted_device == false
  end
end
