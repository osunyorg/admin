class Communication::Block::Component::Number < Communication::Block::Component::Base

  def self.openapi_property_type
    :number
  end

  def default_data
    @default || 0
  end

  def data=(value)
    @data = sanitize_value(value)
  end

  private

  def sanitize_value(value)
    return if value.blank?
    casted_value = value.to_i
    return if min_value.present? && casted_value < min_value
    casted_value
  end

  def min_value
    @options&.fetch(:min, nil)
  end

end
