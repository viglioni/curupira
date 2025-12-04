defmodule CurupiraWeb.DOM do
  @moduledoc """
  DOM manipulation module for CurupiraJS.

  Provides FFI bindings to browser DOM APIs with type-safe Elixir structs.

  ## JavaScript Implementation

  The actual JavaScript implementations are in `js/CurupiraWeb.js`.
  This module only declares the function signatures and types.

  ## Example

      # Query and manipulate DOM
      {:ok, element} = DOM.query_selector("#app")
      updated = DOM.set_inner_text(element, "Hello, World!")
      {:ok, button} = DOM.create_element("button")
      button = DOM.set_attribute(button, "class", "btn-primary")
  """

  use CurupiraJS.FFI

  # ===========================
  # DOM Query Methods
  # ===========================

  @doc """
  Find an element by CSS selector.

  Returns `{:ok, element}` if found, `{:error, :not_found}` otherwise.

  ## Example

      {:ok, element} = DOM.query_selector("#app")
      {:ok, element} = DOM.query_selector(".container")
      {:error, :not_found} = DOM.query_selector("#nonexistent")
  """
  ffi :query_selector, args: [:string], returns: {:option, :any}

  @doc """
  Find all elements matching a CSS selector.

  Returns a list of elements.

  ## Example

      elements = DOM.query_selector_all(".item")
  """
  ffi :query_selector_all, args: [:string], returns: :any

  @doc """
  Find an element by its ID.

  Returns `{:ok, element}` if found, `{:error, :not_found}` otherwise.

  ## Example

      {:ok, element} = DOM.get_by_id("app")
  """
  ffi :get_by_id, args: [:string], returns: {:option, :any}

  # ===========================
  # DOM Creation Methods
  # ===========================

  @doc """
  Create a new DOM element with the given tag name.

  Returns `{:ok, element}`.

  ## Example

      {:ok, div} = DOM.create_element("div")
      {:ok, button} = DOM.create_element("button")
  """
  ffi :create_element, args: [:string], returns: {:ok, :any}

  # ===========================
  # DOM Manipulation Methods
  # ===========================

  @doc "Set the inner HTML of an element."
  ffi :set_inner_html, args: [:any, :string], returns: :any

  @doc "Set the inner text of an element."
  ffi :set_inner_text, args: [:any, :string], returns: :any

  @doc "Set an attribute on an element."
  ffi :set_attribute, args: [:any, :string, :string], returns: :any

  @doc "Get an attribute from an element."
  ffi :get_attribute, args: [:any, :string], returns: {:option, :string}

  @doc "Add a CSS class to an element."
  ffi :add_class, args: [:any, :string], returns: :any

  @doc "Remove a CSS class from an element."
  ffi :remove_class, args: [:any, :string], returns: :any

  @doc "Toggle a CSS class on an element."
  ffi :toggle_class, args: [:any, :string], returns: :any

  # ===========================
  # DOM Tree Manipulation
  # ===========================

  @doc "Append a child element to a parent element."
  ffi :append_child, args: [:any, :any], returns: :any

  @doc "Remove an element from its parent."
  ffi :remove, args: [:any], returns: :any

  @doc "Insert an element below (after) a reference element."
  ffi :append_below, args: [:any, :any], returns: :any

  @doc "Get all children of an element."
  ffi :get_children, args: [:any], returns: :any

  @doc "Get all elements with the given tag name."
  ffi :get_elements_by_tag_name, args: [:string], returns: :any

  # ===========================
  # Style Manipulation
  # ===========================

  @doc "Set a CSS style property on an element."
  ffi :set_style, args: [:any, :string, :string], returns: :any

  @doc "Set multiple style properties at once."
  ffi :set_styles, args: [:any, :any], returns: :any

  # ===========================
  # Dataset (data-* attributes)
  # ===========================

  @doc "Set a data-* attribute on an element."
  ffi :set_dataset, args: [:any, :string, :string], returns: :any

  @doc "Get a data-* attribute from an element."
  ffi :get_dataset, args: [:any, :string], returns: {:option, :string}

  # ===========================
  # Checkbox Helpers
  # ===========================

  @doc "Get a checkbox input by ID."
  ffi :get_checkbox_by_id, args: [:string], returns: {:option, :any}

  @doc "Toggle a checkbox's checked state, or set it to a specific value."
  ffi :switch_checkbox, args: [:string, :any], returns: :ok

  # ===========================
  # Scroll Helpers
  # ===========================

  @doc "Scroll smoothly to an element."
  ffi :scroll_to, args: [:any], returns: :ok

  # ===========================
  # Advanced innerHTML helpers
  # ===========================

  @doc "Edit innerHTML by applying a transformation function."
  ffi :edit_inner_html_with_fn, args: [:any, :any], returns: :any

  # ===========================
  # Utility Functions
  # ===========================

  @doc "Check if an element has a CSS class."
  ffi :has_class?, args: [:any, :string], returns: :any

  @doc "Get all classes from an element as a list."
  ffi :get_class_list, args: [:any], returns: :any

  @doc "Add multiple CSS classes to an element."
  ffi :add_classes, args: [:any, :any], returns: :any

  @doc "Focus an element."
  ffi :focus, args: [:any], returns: :ok

  @doc "Blur (unfocus) an element."
  ffi :blur, args: [:any], returns: :ok

  # ===========================
  # Event Handling
  # ===========================

  @doc "Add an event listener to an element."
  ffi :add_event_listener, args: [:any, :string, :any], returns: :any

  @doc "Remove an event listener from an element."
  ffi :remove_event_listener, args: [:any, :string, :any], returns: :any

  @doc "Add a click event listener to an element."
  ffi :on_click, args: [:any, :any], returns: :any

  @doc "Add a change event listener to an element."
  ffi :on_change, args: [:any, :any], returns: :any

  @doc "Add an input event listener to an element."
  ffi :on_input, args: [:any, :any], returns: :any

  @doc "Add a submit event listener to a form."
  ffi :on_submit, args: [:any, :any], returns: :any

  @doc "Add a keydown event listener to an element."
  ffi :on_keydown, args: [:any, :any], returns: :any

  @doc "Add a keyup event listener to an element."
  ffi :on_keyup, args: [:any, :any], returns: :any

  @doc "Add a mouseenter event listener to an element."
  ffi :on_mouseenter, args: [:any, :any], returns: :any

  @doc "Add a mouseleave event listener to an element."
  ffi :on_mouseleave, args: [:any, :any], returns: :any

  @doc "Add a focus event listener to an element."
  ffi :on_focus, args: [:any, :any], returns: :any

  @doc "Add a blur event listener to an element."
  ffi :on_blur, args: [:any, :any], returns: :any

  # ===========================
  # Event Utilities
  # ===========================

  @doc "Prevent the default action of an event."
  ffi :prevent_default, args: [:any], returns: :ok

  @doc "Stop event propagation (bubbling)."
  ffi :stop_propagation, args: [:any], returns: :ok

  @doc "Get the value from an event target."
  ffi :get_event_value, args: [:any], returns: {:option, :string}

  @doc "Get the checked state from an event target."
  ffi :get_event_checked, args: [:any], returns: :any
end
