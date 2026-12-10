# -*- SkipSchemaAnnotations
class Communication::Website::Configs::QuixotWorkflow < Communication::Website::Configs::Base

  def self.polymorphic_name
    'Communication::Website::Configs::QuixotWorkflow'
  end

  def git_path(website)
    ".github/workflows/quixot.yml"
  end

  def template_static
    "admin/communication/websites/configs/quixot_workflow/static"
  end

end
