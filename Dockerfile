FROM ruby:2.3.8

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies required for building gems and running Rails
RUN sed -i 's/deb.debian.org/archive.debian.org/g' /etc/apt/sources.list && \
    sed -i 's/security.debian.org/archive.debian.org/g' /etc/apt/sources.list && \
    sed -i '/stretch-updates/d' /etc/apt/sources.list && \
    printf 'Acquire::Check-Valid-Until "false";\nAcquire::AllowInsecureRepositories "true";\nAcquire::AllowDowngradeToInsecureRepositories "true";\nAcquire::AllowUnauthenticated "true";\n' > /etc/apt/apt.conf.d/10no-check-valid && \
    apt-get update -qq && \
    apt-get install -y --no-install-recommends --allow-unauthenticated \
      build-essential \
      nodejs \
      sqlite3 \
      libsqlite3-dev \
      libxml2-dev \
      libxslt1-dev \
      git \
      curl && \
    rm -rf /var/lib/apt/lists/*

# Set bundler path to a directory persisted between builds
ENV BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_JOBS=4 \
    BUNDLE_RETRY=5 \
    BUNDLE_WITHOUT=production:uat

WORKDIR /app

# Install bundler compatible with the application's Gemfile
COPY Gemfile Gemfile.lock ./

RUN gem install bundler -v 1.17.3 && \
    bundle _1.17.3_ install

# Copy the rest of the application code
COPY . .

# Expose the port the Rails server will run on
EXPOSE 3000

# Default to development environment
ENV RAILS_ENV=development RACK_ENV=development

# Start the Rails server
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0", "-p", "3000"]
