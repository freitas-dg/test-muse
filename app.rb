# frozen_string_literal: true

# CRUD de usuários em Ruby puro (stdlib, sem gems externas).
#
#   ruby app.rb            # sobe em http://localhost:4567
#   ruby app.rb 8080       # outra porta
#
# Endpoints (JSON):
#   GET    /users          lista todos
#   GET    /users/:id      mostra um
#   POST   /users          cria      { "name": "Ana", "email": "ana@ex.com", "age": 30 }
#   PUT    /users/:id      atualiza  { "name": "Ana Silva" }
#   DELETE /users/:id      remove
#   GET    /health         ok

require "json"
require "webrick"
require_relative "lib/user_store"

PORT = (ARGV[0] || 4567).to_i
STORE = UserStore.new(File.expand_path("data/users.json", __dir__))

server = WEBrick::HTTPServer.new(Port: PORT, Logger: WEBrick::Log.new(File::NULL), AccessLog: [])

def json_body(req)
  body = req.body.to_s.strip
  return {} if body.empty?

  JSON.parse(body)
rescue JSON::ParserError
  nil
end

def send_json(res, status, payload)
  res.status = status
  res["Content-Type"] = "application/json"
  res.body = JSON.generate(payload)
end

server.mount_proc "/" do |req, res|
  if req.path == "/" || req.path == "/index.html"
    res.status = 200
    res["Content-Type"] = "text/html; charset=utf-8"
    res.body = File.read(File.expand_path("public/index.html", __dir__))
    next
  end

  if req.path == "/health"
    send_json(res, 200, { "status" => "ok" })
    next
  end

  unless req.path == "/users" || req.path.match?(%r{\A/users/\d+\z})
    send_json(res, 404, { "error" => "not found" })
    next
  end

  id = req.path.split("/").last.to_i if req.path != "/users"

  case req.request_method
  when "GET"
    if id.nil?
      send_json(res, 200, STORE.all.map(&:to_h))
    else
      user = STORE.find(id)
      user ? send_json(res, 200, user.to_h) : send_json(res, 404, { "error" => "user not found" })
    end
  when "POST"
    attrs = json_body(req)
    if attrs.nil?
      send_json(res, 400, { "error" => "invalid JSON" })
    else
      user, errs = STORE.create(attrs)
      errs.empty? ? send_json(res, 201, user.to_h) : send_json(res, 422, { "errors" => errs })
    end
  when "PUT"
    attrs = json_body(req)
    if attrs.nil?
      send_json(res, 400, { "error" => "invalid JSON" })
    else
      user, errs = STORE.update(id, attrs)
      if errs == ["not found"]
        send_json(res, 404, { "error" => "user not found" })
      elsif errs.empty?
        send_json(res, 200, user.to_h)
      else
        send_json(res, 422, { "errors" => errs })
      end
    end
  when "DELETE"
    STORE.delete(id) ? send_json(res, 200, { "deleted" => true }) : send_json(res, 404, { "error" => "user not found" })
  else
    send_json(res, 405, { "error" => "method not allowed" })
  end
end

trap("INT") { server.shutdown }

puts "CRUD de usuários rodando em http://localhost:#{PORT}"
server.start
