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

        pub fn push(self: *@This(), n: *Node) void {
            n.next = null;
            n.prev = self.last;

            if (self.last) |x| x.next = n else self.first = n;

            self.last = n;
            self.len += 1;
        }

        pub fn pop(self: *@This()) ?*Node {
            const n = self.last orelse return null;
            self.last = n.prev;
            self.len -= 1;

            if (self.last) |x| x.next = null else self.first = null;

            return clearNodePtr(n);
        }

        pub fn shift(self: *@This()) ?*Node {
            const n = self.first orelse return null;
            self.first = n.next;
            self.len -= 1;

            if (self.first) |x| x.prev = null else self.last = null;

            return clearNodePtr(n);
        }

        pub fn unshift(self: *@This(), n: *Node) void {
            n.next = self.first;
            n.prev = null;

            if (self.first) |x| x.prev = n else self.last = n;

            self.first = n;
            self.len += 1;
        }

        pub fn delete(self: *@This(), node: *Node) void {
            var iter = self.first;
            while (iter) |n| : (iter = n.next) {
                if (n != node) continue;

                if (n == self.first) self.first = n.next;
                if (n == self.last) self.last = n.prev;

                if (n.prev) |x| x.next = n.next;
                if (n.next) |x| x.prev = n.prev;

                n.prev = null;
                n.next = null;

                if (self.first) |x| x.prev = null;
                if (self.last) |x| x.next = null;
                self.len -= 1;
            }
        }

        inline fn clearNodePtr(n: *Node) *Node {
            n.next = null;
            n.prev = null;
            return n;
        }
    };
}
