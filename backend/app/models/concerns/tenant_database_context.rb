module TenantDatabaseContext
  SETTING = "app.current_cooperative_id".freeze

  def self.set!(cooperative_id)
    connection = ApplicationRecord.connection
    raise "Tenant context requires an open transaction" unless connection.transaction_open?

    ApplicationRecord.uncached do
      connection.select_value(
        "SELECT set_config(#{connection.quote(SETTING)}, #{connection.quote(cooperative_id.to_s)}, true)"
      )
    end
  end

  def self.clear!
    connection = ApplicationRecord.connection
    raise "Tenant context requires an open transaction" unless connection.transaction_open?

    ApplicationRecord.uncached do
      connection.select_value("SELECT set_config(#{connection.quote(SETTING)}, '', true)")
    end
  end

  def self.with(cooperative_id)
    ApplicationRecord.uncached do
      ApplicationRecord.transaction do
        set!(cooperative_id)
        result = yield
        clear!
        result
      end
    end
  end
end
