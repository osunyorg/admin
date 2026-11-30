module User::WithPerson
  extend ActiveSupport::Concern

  included do
    # Original person
    has_one :person, class_name: 'University::Person', dependent: :nullify

    # Set during registration through an extranet invitation
    attr_accessor :invitation

    delegate :experiences, to: :person

    after_save_commit :sync_person, if: :person
    after_create :find_or_create_person, unless: :server_admin?
  end

  def sync_person_safely
    person_l10n = person.original_localization
    person_l10n.first_name = first_name
    person_l10n.last_name = last_name
    person_l10n.slug = person_l10n.to_s.parameterize
    person_l10n.save
    if should_attach_picture_to_person?
      person.picture.attach(picture.blob)
    elsif should_attach_picture_from_person?
      picture.attach(person.picture.blob)
    end
    person.save
  end

  protected

  def find_or_create_person
    person = invitation&.person || university.people.where(email: email).first_or_initialize
    person_l10n = person.localizations.find_by(language_id: university.default_language_id)
    person.user = self
    person.email = email
    person.localizations_attributes = [
      {
        id: person_l10n&.id, language_id: university.default_language_id,
        first_name: first_name, last_name: last_name
      }
    ]
    person.save
  end

  def person_has_different_picture?
    person.picture.blob_id != picture&.blob_id
  end

  def should_attach_picture_to_person?
    picture.attached? && person_has_different_picture?
  end

  def should_attach_picture_from_person?
    person.picture.attached? && person_has_different_picture?
  end

  def sync_person
    User::SyncPersonJob.perform_later(self)
  end
end
