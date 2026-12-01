function one(set::Exact)
	set.value == x_
    end

function two(set::Exact)
	set.value == xx_
    end

function three(set::Exact)
	set.value == xxx_
    end

function four(set::Exact)
	set.value == xxxx_
    end

function five(set::Exact)
	not(map(x -> x(set), [one, two, three, four]))
    end

function six(set::Exact)
	not(map(x -> x(set), [one, two, three, four]))
    end

function seven(set::Exact)
	not(map(x -> x(set), [one, two, three, four]))
    end

function eight(set::Exact)
	not(map(x -> x(set), [one, two, three, four]))
    end

function nine(set::Exact)
	not(map(x -> x(set), [one, two, three, four]))
    end

function ten(set::Exact)
	not(map(x -> x(set), [one, two, three, four]))
    end