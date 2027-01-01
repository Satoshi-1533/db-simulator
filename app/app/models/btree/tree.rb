class LeafNode
    attr_reader :keys, :values
    attr_accessor :next_leaf
    def initialize(keys = [], values = [])
        @keys = keys
        @values = values
    end

    def leaf? = true

    def get(key)
        @keys.index(key).nil? ? nil : @values[@keys.index(key)] 
    end

    def put(key, value)
        if @keys.include?(key)
            @values[@keys.index(key)] = value
        else
            index = @keys.bsearch_index{ | k | k > key} || @keys.length
            @keys.insert(index, key)
            @values.insert(index, value)
        end
    end
    def split
        mid = @keys.length / 2
        right_keys = @keys.slice!(mid..)
        right_values = @values.slice!(mid..)
        right = LeafNode.new(right_keys, right_values)
        right.next_leaf = @next_leaf
        @next_leaf = right
        [right_keys.first, right]
    end
    def delete(key)
        index = @keys.index(key)
        return if index.nil?
        @keys.delete_at(index)
        @values.delete_at(index)
    end
end

class InternalNode
    attr_reader :keys, :children # childerの数は常にkeysの数+1
    def initialize(keys, children)
        @keys = keys
        @children = children
    end
    def leaf? = false
    def search_child(key)
        index = keys.bsearch_index{ |k| k > key} || keys.length
        @children[index]
    end
    def insert_child(key,right_node)
        index = keys.bsearch_index{ |k| k > key } || @keys.length
        @keys.insert(index, key)
        @children.insert(index + 1, right_node)
    end
    def split
         mid = @keys.length / 2
         right_keys = @keys.slice!(mid..)
         up_key = right_keys.shift
         right_children = @children.slice!(mid+1..)
         [up_key, InternalNode.new(right_keys, right_children)]
    end
end


class BPlusTree
    MAX_KEYS = 3
    attr_reader :root
    def initialize(root = LeafNode.new)
        @root = root
    end
    def get(key)
        node = @root
        node = node.search_child(key) until node.leaf?
        node.get(key)
    end
    def delete(key)
        node = @root
        node = node.search_child(key) until node.leaf?
        node.delete(key)
    end
    def put(key, value)
        path = []
        node = @root
        until node.leaf?
            path.push(node)
            node = node.search_child(key)
        end
        node.put(key,value) 

        while node.keys.length > MAX_KEYS
            up_key, right = node.split
            if path.empty?
                @root = InternalNode.new([up_key], [node, right])
            else
                parent = path.pop
                parent.insert_child(up_key, right)
                node = parent
            end
        end 
    end
    def range(from, to)
        node = @root
        node = node.search_child(from) until node.leaf?
        result = []
        while node
            node.keys.each_with_index do |k, i|
                return result if k > to
                result << node.values[i] if k >= from
            end
            node = node.next_leaf
        end
        result
    end
end


