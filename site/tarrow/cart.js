(function (global) {
  var KEY = "tarrow-cart";

  function read() {
    try {
      var raw = JSON.parse(localStorage.getItem(KEY) || "[]");
      if (!Array.isArray(raw)) return [];
      return raw.filter(function (item) {
        return item && item.id && item.name && item.qty > 0 && typeof item.price === "number";
      });
    } catch (err) {
      return [];
    }
  }

  function write(items) {
    localStorage.setItem(KEY, JSON.stringify(items));
    global.dispatchEvent(new CustomEvent("tarrow-cart"));
  }

  function add(item) {
    var items = read();
    var id = item.name + "|" + item.size;
    var found = null;
    for (var i = 0; i < items.length; i++) {
      if (items[i].id === id) found = items[i];
    }
    if (found) found.qty += 1;
    else {
      items.push({
        id: id,
        name: item.name,
        price: item.price,
        size: item.size,
        box: item.box,
        qty: 1
      });
    }
    write(items);
    return items;
  }

  function setQty(id, qty) {
    var next = [];
    var items = read();
    for (var i = 0; i < items.length; i++) {
      if (items[i].id !== id) next.push(items[i]);
      else if (qty > 0) {
        items[i].qty = qty;
        next.push(items[i]);
      }
    }
    write(next);
    return next;
  }

  function remove(id) {
    write(read().filter(function (item) { return item.id !== id; }));
  }

  function clear() { write([]); }

  function count(items) {
    items = items || read();
    var n = 0;
    for (var i = 0; i < items.length; i++) n += items[i].qty;
    return n;
  }

  function total(items) {
    items = items || read();
    var n = 0;
    for (var i = 0; i < items.length; i++) n += items[i].price * items[i].qty;
    return n;
  }

  function money(n) {
    var rounded = Math.round(n * 100) / 100;
    if (Math.abs(rounded - Math.round(rounded)) < 0.001) return "$" + Math.round(rounded);
    return "$" + rounded.toFixed(2);
  }

  global.TarrowCart = {
    read: read,
    add: add,
    setQty: setQty,
    remove: remove,
    clear: clear,
    count: count,
    total: total,
    money: money
  };
})(window);
