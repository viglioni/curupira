const HtmlWebpackPlugin = require("html-webpack-plugin");
const CopyWebpackPlugin = require("copy-webpack-plugin");
const path = require("path");

const port = process.env.PORT || 4546;

module.exports = (env, argv) => {
  const isProduction = argv.mode === "production";

  return {
    entry: "./js/main.js",
    mode: isProduction ? "production" : "development",
    devtool: isProduction ? "source-map" : "eval-source-map",
    module: {
      rules: [
        {
          test: /\.js$/,
          exclude: /node_modules/,
          use: {
            loader: "babel-loader",
            options: {
              presets: [["@babel/preset-env", { modules: false }]]
            }
          }
        },
        {
          test: /\.s[ac]ss$/i,
          use: ["style-loader", "css-loader", "postcss-loader", "sass-loader"]
        }
      ]
    },
    resolve: {
      extensions: [".js"]
    },
    output: {
      filename: isProduction ? "[name].[contenthash].js" : "bundle.js",
      path: path.resolve(__dirname, "dist"),
      clean: true
    },
    plugins: [
      new HtmlWebpackPlugin({
        template: path.join(__dirname, "index.html"),
        filename: "index.html",
        inject: "body"
      }),
      new CopyWebpackPlugin({
        patterns: [
          { from: "styles", to: "styles", noErrorOnMissing: true },
          { from: "static", to: "static", noErrorOnMissing: true }
        ]
      })
    ],
    devServer: {
      static: {
        directory: path.join(__dirname, "dist")
      },
      compress: true,
      port: port,
      hot: true,
      open: true,
      historyApiFallback: true,
      watchFiles: {
        paths: ['js/**/*.js', 'styles/**/*.scss', 'index.html', 'static/**/*'],
        options: {
          usePolling: false,
        }
      },
      liveReload: true
    }
  };
};
