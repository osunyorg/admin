class ExportMailer < ApplicationMailer
  helper :application # Gives access to all helpers defined within `application_helper`
  default template_path: 'mailers/export'

  def admin_administration_alumni(user, language, alumni_filters: {})
    @user = user
    @language = language
    @university = @user.university
    merge_with_university_infos(@university, {})

    @alumni = @university.people
                .accessible_by(@user.ability)
                .filter_by(alumni_filters, @language)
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

  def admin_administration_cohorts(user, language, cohorts_filters: {}, lifecycle_param: nil)
    @user = user
    @language = language
    @university = @user.university
    merge_with_university_infos(@university, {})

    @cohorts = @university.administration_cohorts
                .accessible_by(@user.ability)
                .filter_by(cohorts_filters, @language)
                .at_lifecycle(lifecycle_param, @language)
                .ordered(@language)

    xlsx = render_to_string(
      template: "admin/administration/cohorts/index",
      formats: [:xlsx],
      handlers: [:axlsx],
      layout: false
    )
    attachments["cohorts-#{Time.now.strftime("%Y%m%d%H%M%S")}.xlsx"] = xlsx

    I18n.with_locale(@language.iso_code.to_sym) do
      mail  from: @university.mail_from[:full],
            to: @user.email,
            subject: t('mailers.export.admin_administration_cohorts.subject') if should_send?(@user.email)
    end
  end
end
