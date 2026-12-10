module Communication::Website::WithQuixotMigration
  extend ActiveSupport::Concern

  included do
    scope :for_optin_quixot_migration, -> (values, language = nil) {
      where(optin_quixot_migration: Array(values).map { |value| value == 'nil' ? nil : value })
    }
  end

  def should_display_quixot_migration_alert?(user:)
    in_production? &&
    hosted_with_deuxfleurs? &&
    optin_quixot_migration.nil? &&
    user &&
    user.ability.can?(:update, self)
  end
end
