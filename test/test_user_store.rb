# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../lib/user_store"

class TestUserStore < Minitest::Test
  def setup
    @dir = Dir.mktmpdir
    @store = UserStore.new(File.join(@dir, "users.json"))
  end

  def test_create_and_find
    user, errs = @store.create({ "name" => "Ana", "email" => "ana@ex.com", "age" => 30 })
    assert_empty errs
    assert_equal "Ana", @store.find(user.id).name
  end

  def test_create_rejects_invalid_email
    _, errs = @store.create({ "name" => "Ana", "email" => "nao-e-email" })
    assert_includes errs, "email is invalid"
  end

  def test_create_rejects_duplicate_email
    @store.create({ "name" => "Ana", "email" => "ana@ex.com" })
    _, errs = @store.create({ "name" => "Outro", "email" => "ana@ex.com" })
    assert_includes errs, "email already taken"
  end

  def test_update_and_delete
    user, = @store.create({ "name" => "Ana", "email" => "ana@ex.com" })
    updated, errs = @store.update(user.id, { "name" => "Ana Silva" })
    assert_empty errs
    assert_equal "Ana Silva", updated.name
    assert @store.delete(user.id)
    assert_nil @store.find(user.id)
  end
end
