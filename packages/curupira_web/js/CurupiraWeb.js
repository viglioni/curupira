/**
 * CurupiraWeb - Browser DOM API bindings
 *
 * Pre-compiled from Elixir FFI declarations to avoid compilation issues.
 * This file is copied to the output directory during build.
 */

export const CurupiraWeb = {
  DOM: {
    // Query selector
    query_selector: (selector) => {
      const el = document.querySelector(selector);
      if (!el) return { error: Symbol.for("not_found") };
      return {
        ok: true,
        value: {
          tag_name: el.tagName.toLowerCase(),
          id: el.id || null,
          class_name: el.className || null,
          __ref__: el
        }
      };
    },

    // Query selector all
    query_selector_all: (selector) => {
      const elements = Array.from(document.querySelectorAll(selector));
      return elements.map(el => ({
        tag_name: el.tagName.toLowerCase(),
        id: el.id || null,
        class_name: el.className || null,
        __ref__: el
      }));
    },

    // Get element by ID
    get_by_id: (id) => {
      const el = document.getElementById(id);
      if (!el) return { error: Symbol.for("not_found") };
      return {
        ok: true,
        value: {
          tag_name: el.tagName.toLowerCase(),
          id: el.id || null,
          class_name: el.className || null,
          __ref__: el
        }
      };
    },

    // Get elements by tag name
    get_elements_by_tag_name: (tagName) => {
      const elements = Array.from(document.getElementsByTagName(tagName));
      return elements.map(el => ({
        tag_name: el.tagName.toLowerCase(),
        id: el.id || null,
        class_name: el.className || null,
        __ref__: el
      }));
    },

    // Create element
    create_element: (tagName) => {
      const el = document.createElement(tagName);
      return {
        ok: true,
        value: {
          tag_name: el.tagName.toLowerCase(),
          id: el.id || null,
          class_name: el.className || null,
          __ref__: el
        }
      };
    },

    // Set inner HTML
    set_inner_html: (element, html) => {
      const el = element.__ref__;
      el.innerHTML = html;
      return element;
    },

    // Set inner text
    set_inner_text: (element, text) => {
      const el = element.__ref__;
      el.innerText = text;
      return element;
    },

    // Get inner text
    get_inner_text: (element) => {
      return element.__ref__.innerText;
    },

    // Set attribute
    set_attribute: (element, name, value) => {
      element.__ref__.setAttribute(name, value);
      return element;
    },

    // Get attribute
    get_attribute: (element, name) => {
      const value = element.__ref__.getAttribute(name);
      return value === null ? { error: Symbol.for("not_found") } : { ok: true, value };
    },

    // Remove attribute
    remove_attribute: (element, name) => {
      element.__ref__.removeAttribute(name);
      return element;
    },

    // Add class
    add_class: (element, className) => {
      element.__ref__.classList.add(className);
      return element;
    },

    // Remove class
    remove_class: (element, className) => {
      element.__ref__.classList.remove(className);
      return element;
    },

    // Toggle class
    toggle_class: (element, className) => {
      element.__ref__.classList.toggle(className);
      return element;
    },

    // Has class
    has_class: (element, className) => {
      return element.__ref__.classList.contains(className);
    },

    // Get class list
    get_class_list: (element) => {
      return Array.from(element.__ref__.classList);
    },

    // Add classes
    add_classes: (element, classNames) => {
      classNames.forEach(cn => element.__ref__.classList.add(cn));
      return element;
    },

    // Set style
    set_style: (element, property, value) => {
      element.__ref__.style[property] = value;
      return element;
    },

    // Set styles
    set_styles: (element, styles) => {
      Object.entries(styles).forEach(([prop, val]) => {
        element.__ref__.style[prop] = val;
      });
      return element;
    },

    // Append child
    append_child: (parent, child) => {
      parent.__ref__.appendChild(child.__ref__);
      return parent;
    },

    // Append below
    append_below: (parent, child, referenceChild) => {
      parent.__ref__.insertBefore(child.__ref__, referenceChild.__ref__.nextSibling);
      return parent;
    },

    // Remove element
    remove: (element) => {
      element.__ref__.remove();
      return Symbol.for("ok");
    },

    // Get children
    get_children: (element) => {
      return Array.from(element.__ref__.children).map(el => ({
        tag_name: el.tagName.toLowerCase(),
        id: el.id || null,
        class_name: el.className || null,
        __ref__: el
      }));
    },

    // Set dataset
    set_dataset: (element, key, value) => {
      element.__ref__.dataset[key] = value;
      return element;
    },

    // Get dataset
    get_dataset: (element, key) => {
      const value = element.__ref__.dataset[key];
      return value === undefined ? null : value;
    },

    // Focus
    focus: (element) => {
      element.__ref__.focus();
      return element;
    },

    // Blur
    blur: (element) => {
      element.__ref__.blur();
      return element;
    },

    // Scroll to
    scroll_to: (element) => {
      element.__ref__.scrollIntoView({ behavior: 'smooth' });
      return element;
    },

    // Event handlers
    add_event_listener: (element, eventType, handler) => {
      element.__ref__.addEventListener(eventType, handler);
      return element;
    },

    remove_event_listener: (element, eventType, handler) => {
      element.__ref__.removeEventListener(eventType, handler);
      return element;
    },

    on_click: (element, handler) => {
      element.__ref__.addEventListener('click', handler);
      return element;
    },

    on_change: (element, handler) => {
      element.__ref__.addEventListener('change', handler);
      return element;
    },

    on_input: (element, handler) => {
      element.__ref__.addEventListener('input', handler);
      return element;
    },

    on_submit: (element, handler) => {
      element.__ref__.addEventListener('submit', (e) => {
        e.preventDefault();
        handler(e);
      });
      return element;
    },

    on_keydown: (element, handler) => {
      element.__ref__.addEventListener('keydown', handler);
      return element;
    },

    on_keyup: (element, handler) => {
      element.__ref__.addEventListener('keyup', handler);
      return element;
    },

    on_mouseenter: (element, handler) => {
      element.__ref__.addEventListener('mouseenter', handler);
      return element;
    },

    on_mouseleave: (element, handler) => {
      element.__ref__.addEventListener('mouseleave', handler);
      return element;
    },

    on_focus: (element, handler) => {
      element.__ref__.addEventListener('focus', handler);
      return element;
    },

    on_blur: (element, handler) => {
      element.__ref__.addEventListener('blur', handler);
      return element;
    },

    // Event utilities
    prevent_default: (event) => {
      event.preventDefault();
      return event;
    },

    stop_propagation: (event) => {
      event.stopPropagation();
      return event;
    },

    get_event_value: (event) => {
      return event.target.value;
    },

    get_event_checked: (event) => {
      return event.target.checked;
    },

    // Checkbox helpers
    get_checkbox_by_id: (id) => {
      const el = document.getElementById(id);
      if (!el || el.type !== 'checkbox') {
        return { error: Symbol.for("not_found") };
      }
      return {
        ok: true,
        value: {
          tag_name: 'input',
          id: el.id || null,
          class_name: el.className || null,
          checked: el.checked,
          __ref__: el
        }
      };
    },

    switch_checkbox: (element) => {
      const el = element.__ref__;
      el.checked = !el.checked;
      return { ...element, checked: el.checked };
    }
  }
};

// Also set as global for easy access
if (typeof window !== 'undefined') {
  window.CurupiraWeb = CurupiraWeb;
} else if (typeof global !== 'undefined') {
  global.CurupiraWeb = CurupiraWeb;
}
