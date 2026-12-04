# frozen_string_literal: true

require "json"

# Represents a user and its validations.
class User
  attr_reader :id, :name, :email, :age

  EMAIL_REGEX = /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/

  def initialize(id:, name:, email:, age: nil)
    @id = id
    @name = name.to_s.strip
    @email = email.to_s.strip.downcase
    @age = age.nil? ? nil : age.to_i
  end

  # Returns an array of validation error messages (empty when valid).
  def errors(existing_emails: [])
    errs = []
    errs << "name is required" if name.empty?
    errs << "email is required" if email.empty?
    errs << "email is invalid" if !email.empty? && !EMAIL_REGEX.match?(email)
    errs << "email already taken" if existing_emails.include?(email)
    errs << "age must be a positive integer" if !age.nil? && age <= 0
    errs
  end

  def valid?(existing_emails: [])
    errors(existing_emails: existing_emails).empty?
  end

  def to_h
    { "id" => id, "name" => name, "email" => email, "age" => age }
  end

  def self.from_h(hash)
    new(id: hash["id"], name: hash["name"], email: hash["email"], age: hash["age"])
  end
end
