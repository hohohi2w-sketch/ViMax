-- Kleine Hilfsfunktionen (Client + Server)
local Util = {}

local suffixes = { "", "K", "Mio", "Mrd", "Bio", "Brd", "Tri", "Trd", "Qa" }

function Util.Format(n)
	n = tonumber(n) or 0
	local neg = n < 0
	if neg then
		n = -n
	end
	local out
	if n < 1000 then
		if n == math.floor(n) or n >= 100 then
			out = tostring(math.floor(n))
		else
			out = string.format("%.1f", n)
		end
	else
		local i = 1
		while n >= 1000 and i < #suffixes do
			n = n / 1000
			i = i + 1
		end
		if n >= 100 then
			out = string.format("%.0f%s", n, suffixes[i])
		elseif n >= 10 then
			out = string.format("%.1f%s", n, suffixes[i])
		else
			out = string.format("%.2f%s", n, suffixes[i])
		end
	end
	return (neg and "-" or "") .. out
end

function Util.FormatTime(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

function Util.Clamp(x, a, b)
	if x < a then
		return a
	elseif x > b then
		return b
	end
	return x
end

function Util.Lerp(a, b, t)
	return a + (b - a) * t
end

return Util
