const { webpackConfig, merge } = require('@rails/webpacker');
const webpack = require('webpack');

const customConfig = {
  resolve: {
    extensions: ['.css']
  },
  plugins: [new webpack.ProvidePlugin({
    Rails: '@rails/ujs'
  })],
  module: {
    rules: [
      {
        test: /\.js$/,
        use: {
          loader: 'babel-loader',
          options: {
            presets: [
              [
                '@babel/preset-env',
                {
                  targets: '> 0.25%, not dead',
                  useBuiltIns: 'usage',
                  corejs: 3
                }
              ]
            ],
            plugins: [
              '@babel/plugin-syntax-optional-chaining',
              '@babel/plugin-syntax-nullish-coalescing-operator'
            ]
          }
        },
        exclude: /node_modules/
      }
    ]
  }
};

module.exports = merge(webpackConfig, customConfig);
