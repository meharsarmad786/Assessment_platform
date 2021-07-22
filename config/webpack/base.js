const { webpackConfig, merge} = require('@rails/webpacker')
const webpack = require('webpack');

const customConfig = {
  resolve: {
    extensions: ['.css']
  },
  plugins: [new webpack.ProvidePlugin({
    $: 'jquery/src/jquery',
    jQuery: 'jquery/src/jquery',
    Rails: '@rails/ujs'
  })]
}

module.exports = merge(webpackConfig, customConfig)
