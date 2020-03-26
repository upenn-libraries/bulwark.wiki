#!/usr/bin/env ruby

repos = Repo.where(:id => $ID_START..$ID_END)

repos.each do |repo|
  repo.endpoint.each do |ep|
    ep.source.gsub!("/data","")
    ep.problems = {}
    ep.save!
    repo.save!
  end
end
