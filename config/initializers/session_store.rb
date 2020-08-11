unless ENV["BALROG"]
  Rails.application.config.session_store :active_record_store, :key => '_gec_session'
end
