require "test_helper"

# The engine's locale files: every language has the same keys, and every value is a string (an
# unquoted YAML 1.1 word such as Yes/No/On/Off would load as a boolean, not as the label).
class LocalesTest < ActiveSupport::TestCase
  LOCALE_FILES = Dir[File.expand_path("../config/locales/*.yml", __dir__)]

  def leaves(hash, prefix = nil)
    hash.flat_map do |key, value|
      path = [prefix, key].compact.join(".")
      value.is_a?(Hash) ? leaves(value, path) : [[path, value]]
    end
  end

  def translations
    LOCALE_FILES.to_h do |file|
      locale, tree = YAML.load_file(file).first
      [locale, leaves(tree).to_h]
    end
  end

  test "the engine ships English and Italian" do
    assert_equal %w[en it], translations.keys.sort
  end

  test "English and Italian have the same keys" do
    en, it = translations.values_at("en", "it")
    assert_equal en.keys.sort, it.keys.sort
  end

  test "every translation is a non-empty string" do
    translations.each do |locale, entries|
      entries.each do |key, value|
        assert_kind_of String, value, "#{locale}.#{key} is #{value.inspect}"
        assert_predicate value, :present?, "#{locale}.#{key} is empty"
      end
    end
  end

  test "the confirmation buttons are translated as text" do
    assert_equal "Yes", I18n.t(:ask_yes, locale: :en)
    assert_equal "Si", I18n.t(:ask_yes, locale: :it)
    assert_equal "Process", I18n.t("barcode.action.name", locale: :en)
    assert_equal "Elabora", I18n.t("barcode.action.name", locale: :it)
  end
end
