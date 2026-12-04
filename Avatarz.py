from rbxmReader import rbxmReader, Instance


def main():
    # tree = rbxmReader("Avatarz.rbxm")
    tree_orig = rbxmReader("Ado_orig.rbxm")
    tree_copy = rbxmReader("Ado_copy.rbxm")

    assert tree_orig.keys() == tree_copy.keys()
    for i in range(-1, len(tree_orig)-1):
        assert i in tree_orig and i in tree_copy
        inst_orig: Instance = tree_orig[i]
        inst_copy: Instance = tree_copy[i]
        _ = inst_orig == inst_copy


if __name__ == "__main__":
    main()
