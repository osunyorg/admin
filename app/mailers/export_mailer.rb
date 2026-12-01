class ExportMailer < ApplicationMailer
  helper :application # Gives access to all helpers defined within `application_helper`
  default template_path: 'mailers/export'

  def admin_administration_alumni(user, language, alumni_filters: {})
    @user = user
    @language = language
    @university = @user.university
    merge_with_university_infos(@university, {})

    @alumni = @university.people
                .accessible_by(Ability.for(@user))
                .filter_by(ActionController::Parameters.new(alumni_filters), @language)
                .alumni
                .includes(:cohorts)
                .ordered(@language)

    xlsx = render_to_string(
      template: "admin/administration/alumni/index",
      formats: [:xlsx],
      handlers: [:axlsx],
      layout: false
    )
    attachments["alumni-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx"] = xlsx

    I18n.with_locale(@language.iso_code.to_sym) do
      mail  from: @university.mail_from[:full],
            to: @user.email,
            subject: t('mailers.export.admin_administration_alumni.subject') if should_send?(@user.email)
    end
  end
end
