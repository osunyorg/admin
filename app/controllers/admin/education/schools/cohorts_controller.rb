class Admin::Education::Schools::CohortsController < Admin::Education::Schools::ApplicationController
  load_and_authorize_resource class: Administration::Cohort, through: :school, through_association: :administration_cohorts

  include Admin::Localizable

  def index
    respond_to do |format|
      format.html {
        @filtered = @cohorts.filter_by(params[:filters], current_language)
        @cohorts = @filtered.at_lifecycle(params[:lifecycle], current_language)
                            .ordered
                            .page(params[:page])
        breadcrumb
      }
      format.xlsx {
        ExportMailer.admin_education_school_cohorts(
          current_user,
          current_language,
          cohorts_filters: params[:filters]&.to_unsafe_hash,
          lifecycle_param: params[:lifecycle],
          school: @school
        ).deliver_later
        redirect_back(fallback_location: admin_education_school_cohorts_path(@school), notice: t('admin.export.processing'))
      }
    end
  end

  protected

  def breadcrumb
    super
    add_breadcrumb Administration::Cohort.model_name.human(count: 2)
  end

end
