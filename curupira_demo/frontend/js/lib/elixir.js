/**
 * Elixir namespace - Global namespace for Elixir stdlib modules
 *
 * This module exports a global `Elixir` object that contains all standard library
 * modules. Generated code references these as `Elixir.ModuleName.function()`.
 */

import { Enum } from './enum.js';
import { ElixirString } from './string.js';
import { ElixirMap } from './map.js';
import { Range } from './range.js';
import { JSON } from './json.js';
import { HTTP, HTTPResponse } from './http.js';
import { IO } from './io.js';
import { CurupiraWeb } from './curupira_web.js';

/**
 * Global Elixir namespace containing all stdlib modules
 *
 * Usage in generated code:
 *   Elixir.IO.puts("hello")
 *   Elixir.Enum.map(list, fn)
 *   Elixir.String.upcase("hello")
 *   Elixir.CurupiraWeb.DOM.query_selector("#app")
 */
export const Elixir = {
  IO,
  Enum,
  String: ElixirString,
  Map: ElixirMap,
  Range,
  JSON,
  HTTP,
  HTTPResponse,
  CurupiraWeb,

  // Kernel module (basic operations)
  Kernel: {
    // Placeholder for future Kernel functions
    // e.g., inspect, length, hd, tl, etc.
  }
};

// Also set as global for easy access in browser
if (typeof window !== 'undefined') {
  window.Elixir = Elixir;
} else if (typeof global !== 'undefined') {
  global.Elixir = Elixir;
}
