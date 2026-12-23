# Reads `<field>_en` / `<field>_hi` columns by current locale, falling back to English.
module Localizable
  extend ActiveSupport::Concern

  class_methods do
    def localizes(*fields)
      fields.each do |f|
        define_method(f) do
          (I18n.locale == :hi && self["#{f}_hi"].presence) || self["#{f}_en"]
        end
      end
    end
  end
end
