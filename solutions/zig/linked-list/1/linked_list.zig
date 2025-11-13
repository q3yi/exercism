pub fn LinkedList(comptime T: type) type {
    return struct {
        pub const Node = struct {
            prev: ?*Node = null,
            next: ?*Node = null,
            data: T,
        };

        first: ?*Node = null,
        last: ?*Node = null,
        len: usize = 0,

        pub fn push(self: *@This(), node: *Node) void {
            node.next = null;
            node.prev = self.last;

            if (self.last) |last| {
                last.next = node;
            } else {
                self.first = node;
            }

            self.last = node;
            self.len += 1;
        }

        pub fn pop(self: *@This()) ?*Node {
            if (self.last) |last| {
                self.last = last.prev;
                last.prev = null;

                if (self.last) |p| p.next = null;
                if (self.first.? == last) self.first = null;

                self.len -= 1;
                return last;
            }
            return null;
        }

        pub fn shift(self: *@This()) ?*Node {
            if (self.first) |first| {
                self.first = first.next;
                first.next = null;

                if (self.first) |p| p.prev = null;
                if (self.last.? == first) self.last = null;

                self.len -= 1;
                return first;
            }
            return null;
        }

        pub fn unshift(self: *@This(), node: *Node) void {
            node.next = self.first;
            node.prev = null;

            if (self.first) |first| {
                first.prev = node;
            } else {
                self.last = node;
            }

            self.first = node;
            self.len += 1;
        }

        pub fn delete(self: *@This(), node: *Node) void {
            if (self.first) |first| {
                if (first == node) {
                    _ = self.shift();
                    return;
                }
            }
            if (self.last) |last| {
                if (last == node) {
                    _ = self.pop();
                    return;
                }
            }

            var temp = self.first;
            var found = false;
            while (temp) |cur| {
                if (cur == node) {
                    found = true;
                    break;
                }
                temp = cur.next;
            }

            if (!found) return;

            const prev = node.prev;
            const next = node.next;

            if (prev) |p| p.next = next;
            if (next) |n| n.prev = prev;

            node.prev = null;
            node.next = null;

            self.len -= 1;
        }
    };
}
