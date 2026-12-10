class Quixot

  S3_ENDPOINT = 'https://s3.nodc.eu'
  S3_REGION = 'eu'

  API_BASE_URL = 'https://resourcemanager.nodc.eu/v1/'
  API_SIGV4_SERVICE = 'resourcemanager'
  API_SIGV4_REGION = 'eu'

  def create_bucket(host)
    response = client.post("website/#{host}")
    raise if response.status != 200
    {
      identifier: response.body.dig('vhost', 'domain'),
      access_key_id: response.body.dig('access_key_id'),
      secret_access_key: response.body.dig('secret_access_key')
    }
  end

  def rename_bucket(host, new_identifier)
    params = "{ \"vhost\": \"#{new_identifier}\" }"
    response = client.patch("website/#{host}", params)
    response.status == 200
  end

  def empty_and_delete_bucket(host)
    delete_bucket(host) if empty_bucket(host)
  end

  def empty_bucket(host)
    response = client.get("website/#{host}")
    s3 =  Aws::S3::Resource.new(
            endpoint: S3_ENDPOINT,
            region: S3_REGION,
            access_key_id: response.body.dig('access_key_id'),
            secret_access_key: response.body.dig('secret_access_key')
          )
    bucket = s3.bucket(host)
    bucket.objects.batch_delete!
    true
  rescue
    false
  end

  def delete_bucket(host)
    response = client.delete("website/#{host}")
    response.status == 200
  end

  protected

  def client
    @client ||= Faraday.new(url: API_BASE_URL) do |faraday|
      faraday.request :aws_sigv4,
        service: API_SIGV4_SERVICE,
        region: API_SIGV4_REGION,
        access_key_id: ENV['QUIXOT_ACCESS_KEY_ID'],
        secret_access_key: ENV['QUIXOT_SECRET_ACCESS_KEY']

      faraday.response :json
    end
  end

end
