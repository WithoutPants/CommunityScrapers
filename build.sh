#!/bin/bash

# builds a repository of scrapers
# outputs to _site with the following structure:
# <scraper_id>/<version>/<scraper_id>.yml

rm -rf _site

buildScraper() 
{
    f=$1
    # get the scraper id from the filename
    scraper_id=$(basename "$f" .yml)

    echo "Processing $scraper_id"

    # create a directory for the scraper
    mkdir -p "_site/$scraper_id"
    # create a directory for the version
    version=$(git log -n 1 --pretty=format:%h -- "$f")
    updated=$(git log -n 1 --date="format:%F %T %z" --pretty=format:%ad -- "$f")
    mkdir -p "_site/$scraper_id/$version"
    # copy the scraper to the version directory
    cp "$f" "_site/$scraper_id/$version/$scraper_id.yml"

    # write manifest
    echo "id: $scraper_id
name: $scraper_id
version: $version
date: $updated
files: 
  - $scraper_id.yml" > "_site/$scraper_id/$version/manifest.yml"

    # copy other files
    if [ $(dirname "$f") != "./scrapers" ]; then
        for ff in $(dirname "$f")/*; do
            if [ "$ff" != "$f" ]; then
                cp "$ff" "_site/$scraper_id/$version/"
                echo "  - $(basename "$ff")" >> "_site/$scraper_id/$version/manifest.yml"
            fi
        done
        # add to manifest
    fi

    # write to spec index
    echo "$scraper_id:
  id: $scraper_id
  name: $scraper_id
  currentVersion: $version
  updated: $updated
  versions:
    - $version" >> _site/index.yml
}

# find all yml files in ./scrapers - these are packages individually
for f in ./scrapers/*.yml; do 
    buildScraper "$f"
done

for f in ./scrapers/*/*.yml; do 
    buildScraper "$f"
done
