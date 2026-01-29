# frozen_string_literal: true

class Rack::Attack
  # Throttle all requests by IP (60 requests per minute)
  throttle("req/ip", limit: 60, period: 1.minute) do |req|
    req.ip unless req.path.start_with?("/assets")
  end

  # Limit login attempts by IP address
  throttle("logins/ip", limit: 5, period: 20.seconds) do |req|
    if req.path == "/session" && req.post?
      req.ip
    end
  end

  # Limit login attempts by email
  throttle("logins/email", limit: 5, period: 1.minute) do |req|
    if req.path == "/session" && req.post?
      req.params["email_address"].to_s.downcase.gsub(/\s+/, "").presence
    end
  end

  # Limit password reset requests
  throttle("password_resets/ip", limit: 5, period: 1.hour) do |req|
    if req.path == "/passwords" && req.post?
      req.ip
    end
  end

  # Limit public booking requests by token
  throttle("bookings/token", limit: 30, period: 1.minute) do |req|
    if req.path.match?(%r{^/book/})
      # Extract token from path
      req.path.split("/")[2]
    end
  end

  # Limit public payment requests (stricter)
  throttle("payments/token", limit: 10, period: 1.minute) do |req|
    if req.path.match?(%r{^/pay/}) && req.post?
      req.path.split("/")[2]
    end
  end

  # Limit booking confirmations by IP
  throttle("bookings/ip", limit: 20, period: 1.minute) do |req|
    if req.path.match?(%r{^/book/}) && req.post?
      req.ip
    end
  end

  # Rate limit client creation (sensitive PHI data)
  throttle("clients/create", limit: 10, period: 1.minute) do |req|
    if req.path == "/clients" && req.post?
      req.ip
    end
  end

  # Rate limit clinical note viewing (sensitive PHI data)
  throttle("clinical_notes/view", limit: 30, period: 1.minute) do |req|
    if req.path.match?(%r{^/appointments/\d+/clinical_note}) && req.get?
      req.ip
    end
  end

  # Rate limit invoice viewing (sensitive financial data)
  throttle("invoices/view", limit: 30, period: 1.minute) do |req|
    if req.path.match?(%r{^/invoices/\d+}) && req.get?
      req.ip
    end
  end

  # Block suspicious requests
  blocklist("block/bad_paths") do |req|
    Rack::Attack::Fail2Ban.filter("pentest-#{req.ip}", maxretry: 3, findtime: 10.minutes, bantime: 1.hour) do
      CGI.unescape(req.query_string) =~ /<\s*script|union.*select|\.\.\/|etc\/passwd/i ||
        req.path =~ /\.php$|wp-|wordpress|\.env$/i
    end
  end

  # Custom response for throttled requests
  self.throttled_responder = lambda do |req|
    retry_after = (req.env["rack.attack.match_data"] || {})[:period]
    [
      429,
      { "Content-Type" => "application/json", "Retry-After" => retry_after.to_s },
      [{ error: "Rate limit exceeded. Try again later." }.to_json]
    ]
  end

  # Custom response for blocked requests
  self.blocklisted_responder = lambda do |req|
    [403, { "Content-Type" => "text/plain" }, ["Forbidden"]]
  end
end
