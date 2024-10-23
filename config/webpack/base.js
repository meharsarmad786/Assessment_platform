const { webpackConfig, merge} = require('shakapacker')
const webpack = require('webpack');

const customConfig = {
  resolve: {
    extensions: ['.css']
  },
  plugins: [new webpack.ProvidePlugin({
    Rails: '@rails/ujs'
  })]
}

module.exports = merge(webpackConfig, customConfig)
