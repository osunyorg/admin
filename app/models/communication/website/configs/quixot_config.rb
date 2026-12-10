# -*- SkipSchemaAnnotations
class Communication::Website::Configs::QuixotConfig < Communication::Website::Configs::Base

  def self.polymorphic_name
    'Communication::Website::Configs::QuixotConfig'
  end

  def git_path(website)
    "quix.toml"
  end

  def template_static
    "admin/communication/websites/configs/quixot_config/static"
  end

end
