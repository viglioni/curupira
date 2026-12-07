/**
 * IO module - Basic input/output operations for JavaScript
 *
 * Provides Elixir-style IO functions that wrap JavaScript console methods.
 */

export const IO = {
  /**
   * Writes a message to standard output (console)
   *
   * @param {*} message - The message to print
   * @returns {:ok} - Always returns :ok atom
   */
  puts(message) {
    // Don't convert to string - let console.log handle objects properly
    console.log(message);
    return Symbol.for("ok");
  },

  /**
   * Writes a term and returns it (for debugging)
   *
   * @param {*} term - The term to inspect
   * @param {Object} opts - Options (currently unused)
   * @returns {*} - Returns the term unchanged
   */
  inspect(term, opts = {}) {
    console.log(term);
    return term;
  },

  /**
   * Writes an error message to standard error (console.error)
   *
   * @param {*} message - The error message
   * @returns {:ok} - Always returns :ok atom
   */
  warn(message) {
    // Don't convert to string - let console.warn handle objects properly
    console.warn(message);
    return Symbol.for("ok");
  }
};
