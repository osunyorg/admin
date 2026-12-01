class Admin::Administration::AlumniController < Admin::Administration::ApplicationController
  load_and_authorize_resource class: University::Person::Alumnus,
                              through: :current_university,
                              through_association: :people

  include Admin::Localizable

  def index
    respond_to do |format|
      format.html {
        @alumni = @alumni.filter_by(params[:filters], current_language)
                         .alumni
                         .ordered(current_language)
                         .page(params[:page])
        breadcrumb
      }
      format.xlsx {
        ExportMailer.admin_administration_alumni(
          current_user,
          current_language,
          alumni_filters: params[:filters]&.to_unsafe_hash
        ).deliver_later
        redirect_back(fallback_location: admin_administration_alumni_path, notice: t('admin.export.processing'))
      }
    end
  end

  def show
    @cohorts = @alumnus.cohorts.ordered.page(params[:cohorts_page])
    breadcrumb
  end

  protected

  def current_subnav_context
    'navigation/admin/administration'
  end

  def breadcrumb
    add_breadcrumb t('admin.dashboard'), admin_root_path(website_id: nil)
    add_breadcrumb Administration.model_name.human, admin_administration_root_path
    add_breadcrumb University::Person::Alumnus.model_name.human(count: 2), admin_administration_alumni_path
    add_breadcrumb @l10n, admin_administration_alumnus_path(@alumnus) if @alumnus
  end

end
