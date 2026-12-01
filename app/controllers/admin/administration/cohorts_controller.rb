class Admin::Administration::CohortsController < Admin::Administration::ApplicationController
  load_and_authorize_resource class: Administration::Cohort,
                              through: :current_university,
                              through_association: :administration_cohorts,
                              except: :restore

  include Admin::HasStaticAction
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
        ExportMailer.admin_administration_cohorts(
          current_user,
          current_language,
          cohorts_filters: params[:filters]&.to_unsafe_hash,
          lifecycle_param: params[:lifecycle]
        ).deliver_later
        redirect_back(fallback_location: admin_administration_cohorts_path, notice: t('admin.export.processing'))
      }
    end
  end

  def show
    breadcrumb
  end

  def destroy
    program = @cohort.program
    label = @cohort.to_s_in(current_language)
    @cohort.destroy
    redirect_back fallback_location: admin_administration_program_cohorts_path(program),
                  notice: t('admin.successfully_destroyed_html', model: label)
  end

  def restore
    @cohort = current_university.administration_cohorts.only_deleted.find(params[:id])
    authorize!(:restore, @cohort)
    @cohort.restore(recursive: true)
    redirect_to admin_administration_cohort_path(@cohort),
                notice: t('admin.successfully_restored_html', model: @cohort.to_s_in(current_language))
  end

  protected

  def breadcrumb
    super
    add_breadcrumb Administration::Cohort.model_name.human(count: 2), admin_administration_cohorts_path
    breadcrumb_for @cohort
  end

  def cohort_params
    params.require(:administration_cohort)
          .permit(:program_id, :academic_year_id, :name)
  end
end
