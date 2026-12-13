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

  TEXTS = {
    en: %w[Yes Cancel Error Success Question] + ['Manual input', 'Barcode found', 'Barcode cannot be empty', 'Send',
                                                 'Loading', 'Process'],
    it: %w[Si Annulla Errore Successo Domanda] +
        ['Inserimento Manuale', 'Il codice a barre letto è stato trovato',
         'Il codice a barre letto non può essere vuoto', 'Invia', 'Caricamento', 'Elabora']
  }.freeze
  KEYS = %w[ask_yes ask_no error success question manual_barcode barcode_found barcode_cannot_be_empty send loading
            barcode.action.name].freeze

  test "DEC-026 the texts" do
    TEXTS.each do |locale, texts|
      assert_equal texts, KEYS.map { |key| I18n.t(key, locale: locale) }, locale
    end
  end

  test "DEC-027 setting labels and parity" do
    assert_equal "Scan Mode (auto, kp, ws)", I18n.t("settings.names.datawedge_scan_mode", locale: :en)
    assert_equal "Modalità di Scansione (auto, kp, ws)", I18n.t("settings.names.datawedge_scan_mode", locale: :it)
    assert_equal "Keyboard Emulator Mode (not used, scans are always read on keydown)",
                 I18n.t("settings.names.datawedge_kp_mode", locale: :en)
    assert_equal "Modalità di Emulazione Tastiera (non usata, la scansione è sempre letta su keydown)",
                 I18n.t("settings.names.datawedge_kp_mode", locale: :it)
    assert_equal "DataWedge WebSocket address (default 127.0.0.1)",
                 I18n.t("settings.names.datawedge_ws_address", locale: :en)
    assert_equal "Porta WebSocket DataWedge (predefinita 12345)",
                 I18n.t("settings.names.datawedge_ws_port", locale: :it)
    en, it = translations.values_at("en", "it")
    assert_equal en.keys.sort, it.keys.sort
  end
end
