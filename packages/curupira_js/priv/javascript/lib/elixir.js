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
 * Helper utilities for creating Elixir data structures from JavaScript
 */
export const ElixirHelpers = {
  /**
   * Create an Elixir atom from a string
   * @param {string} name - Atom name
   * @returns {Symbol} JavaScript Symbol representing the atom
   *
   * @example
   * ElixirHelpers.atom("ok")  // Symbol.for("ok")
   */
  atom: (name) => Symbol.for(name),

  /**
   * Create an Elixir tuple
   * @param {...any} elements - Tuple elements
   * @returns {Object} Object representing an Elixir tuple
   *
   * @example
   * ElixirHelpers.tuple(ElixirHelpers.atom("ok"), "value")  // {:ok, "value"}
   * ElixirHelpers.tuple(ElixirHelpers.atom("error"), ElixirHelpers.atom("not_found"))  // {:error, :not_found}
   */
  tuple: (...elements) => ({
    __tuple__: true,
    values: elements
  }),

  /**
   * Create {:ok, value} tuple
   * @param {any} value - Success value
   * @returns {Object} {:ok, value} tuple
   *
   * @example
   * ElixirHelpers.ok(element)  // {:ok, element}
   */
  ok: (value) => ({
    __tuple__: true,
    values: [Symbol.for("ok"), value]
  }),

  /**
   * Create {:error, reason} tuple
   * @param {any} reason - Error reason (usually an atom or string)
   * @returns {Object} {:error, reason} tuple
   *
   * @example
   * ElixirHelpers.error(ElixirHelpers.atom("not_found"))  // {:error, :not_found}
   * ElixirHelpers.error("Something went wrong")    // {:error, "Something went wrong"}
   */
  error: (reason) => ({
    __tuple__: true,
    values: [Symbol.for("error"), reason]
  })
};

/**
 * Global Elixir namespace containing all stdlib modules
 *
 * Usage in generated code:
 *   Elixir.IO.puts("hello")
 *   Elixir.Enum.map(list, fn)
 *   Elixir.String.upcase("hello")
 *   Elixir.CurupiraWeb.DOM.query_selector("#app")  // if CurupiraWeb is available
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

  // Helper functions for FFI development
  ...ElixirHelpers,

  // Kernel module (basic operations)
  Kernel: {
    // Placeholder for future Kernel functions
    // e.g., inspect, length, hd, tl, etc.
  }
};

// Also set as global for easy access in browser
if (typeof window !== 'undefined') {
  window.Elixir = Elixir;
  window.CurupiraWeb = CurupiraWeb;
} else if (typeof global !== 'undefined') {
  global.Elixir = Elixir;
  global.CurupiraWeb = CurupiraWeb;
}
