class LeafNode
    attr_reader :keys, :values
    attr_accessor :nextLeaf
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
end


class BPlusTree
    def initialize(root = LeafNode.new)
        @root = root
    end
    def get(key)
        node = @root
        node = node.search_child(key) until node.leaf?
        node.get(key)
    end
end