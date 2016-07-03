function Stack(array) {
  if (array) {
    this.stack = array.reverse();
  } else {
    this.stack = [];
  }

  this.pop = function () {
    return this.stack.pop();
  };

  this.push = function (item) {
    this.stack.push(item);
  };

  this.splice = function (count) {
    return this.stack.splice(-1, count)
  };

  this.length = function () {
    return this.stack.length;
  };

}
