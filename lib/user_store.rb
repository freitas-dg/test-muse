# frozen_string_literal: true

require "json"
require "fileutils"
require_relative "user"

# JSON-file backed store for users. Thread-safe for the single-process server.
class UserStore
  def initialize(path)
    @path = path
    @mutex = Mutex.new
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "[]") unless File.exist?(path)
  end

  def all
    @mutex.synchronize { load_users }
  end

  def find(id)
    all.find { |u| u.id == id.to_i }
  end

  # Returns [user, errors]. On success errors is empty.
  def create(attrs)
    @mutex.synchronize do
      users = load_users
      user = User.new(id: next_id(users), name: attrs["name"], email: attrs["email"], age: attrs["age"])
      errs = user.errors(existing_emails: users.map(&:email))
      return [nil, errs] unless errs.empty?

      users << user
      save_users(users)
      [user, []]
    end
  end

  # Returns [user, errors] or [nil, ["not found"]].
  def update(id, attrs)
    @mutex.synchronize do
      users = load_users
      user = users.find { |u| u.id == id.to_i }
      return [nil, ["not found"]] if user.nil?

      updated = User.new(
        id: user.id,
        name: attrs.fetch("name", user.name),
        email: attrs.fetch("email", user.email),
        age: attrs.fetch("age", user.age)
      )
      others = users.reject { |u| u.id == user.id }.map(&:email)
      errs = updated.errors(existing_emails: others)
      return [nil, errs] unless errs.empty?

      users[users.index(user)] = updated
      save_users(users)
      [updated, []]
    end
  end

  # Returns true when a user was deleted.
  def delete(id)
    @mutex.synchronize do
      users = load_users
      before = users.size
      users.reject! { |u| u.id == id.to_i }
      save_users(users) if users.size != before
      users.size != before
    end
  end

  private

  def load_users
    JSON.parse(File.read(@path)).map { |h| User.from_h(h) }
  rescue JSON::ParserError
    []
  end

  def save_users(users)
    File.write(@path, JSON.pretty_generate(users.map(&:to_h)))
  end

  def next_id(users)
    (users.map(&:id).max || 0) + 1
  end
end
