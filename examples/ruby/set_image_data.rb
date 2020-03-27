#!/usr/bin/env ruby

repos = Repo.where(:id => $ID_START..$ID_END)

repos.each do |repo|
  next unless repo.images_to_render['iiif'].present?
  puts "Setting image data for #{repo.unique_identifier}..."
  repo.images_to_render['iiif'] = {}
  repo.set_image_data
  puts "#{repo.unique_identifier} image data set"
  `curl http://mdproc.library.upenn.edu:9292/records/#{repo.names.fedora}/create?format=iiif_presentation`
  puts "#{repo.names.fedora} manifest generated"
end
