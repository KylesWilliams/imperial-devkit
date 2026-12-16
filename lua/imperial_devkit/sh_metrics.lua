-- Explicit opt-in instrumentation. Never replaces global hooks or net functions.
ImperialDevKit = ImperialDevKit or {}
local D = ImperialDevKit
D.Version = "0.2.0"
D.Enabled = D.Enabled or false
D.Metrics = D.Metrics or {}
local maxLabels = 256
local function pack(...) return {n = select("#", ...), ...} end

function D.SetEnabled(enabled) D.Enabled = enabled == true end
function D.Reset() D.Metrics = {} end
function D.Record(label, seconds, failed)
    if not D.Enabled or type(label) ~= "string" or type(seconds) ~= "number" then return end
    if #label == 0 or #label > 96 or seconds < 0 or seconds ~= seconds or seconds == math.huge then return end
    local row = D.Metrics[label]
    if not row then
        local count = 0
        for _ in pairs(D.Metrics) do count = count + 1 end
        if count >= maxLabels then return end
        row = {calls = 0, total = 0, peak = 0, errors = 0}
        D.Metrics[label] = row
    end
    row.calls = row.calls + 1
    row.total = row.total + seconds
    row.peak = math.max(row.peak, seconds)
    if failed then row.errors = row.errors + 1 end
end

function D.Measure(label, callback, ...)
    if not D.Enabled then return callback(...) end
    local started = SysTime()
    local result = pack(pcall(callback, ...))
    D.Record(label, SysTime() - started, not result[1])
    if not result[1] then error(result[2], 0) end
    return unpack(result, 2, result.n)
end

function D.Wrap(label, callback)
    assert(type(callback) == "function", "callback must be a function")
    return function(...) return D.Measure(label, callback, ...) end
end

function D.Snapshot()
    local rows = {}
    for label, metric in pairs(D.Metrics) do
        rows[#rows + 1] = {label = label, calls = metric.calls,
            average = metric.total / metric.calls * 1000, peak = metric.peak * 1000,
            total = metric.total * 1000, errors = metric.errors}
    end
    table.sort(rows, function(a, b)
        if a.total == b.total then return a.label < b.label end
        return a.total > b.total
    end)
    return rows
end

function D.CountHooks()
    local rows = {}
    for event, handlers in pairs(hook.GetTable()) do
        local count = 0
        for _ in pairs(handlers) do count = count + 1 end
        rows[#rows + 1] = {event = tostring(event), count = count}
    end
    table.sort(rows, function(a,b) return a.event < b.event end)
    return rows
end

-- Opt-in metadata counters only: no packet contents or player identifiers.
D.NetworkMetrics = D.NetworkMetrics or {}
function D.ResetNetwork() D.NetworkMetrics = {} end
function D.RecordNetwork(direction, name, bits)
    if not D.Enabled then return false end
    if direction~="send" and direction~="receive" then return false end
    if type(name)~="string" or #name<1 or #name>96 then return false end
    if type(bits)~="number" or bits~=bits or bits<0 or bits>1048576 or bits%1~=0 then return false end
    local key=direction..":"..name
    local row=D.NetworkMetrics[key]
    if not row then
        local count=0
        for _ in pairs(D.NetworkMetrics) do count=count+1 end
        if count>=256 then return false end
        row={direction=direction,name=name,messages=0,bits=0,peak=0}
        D.NetworkMetrics[key]=row
    end
    row.messages=row.messages+1
    row.bits=row.bits+bits
    row.peak=math.max(row.peak,bits)
    return true
end
function D.NetworkSnapshot()
    local rows={}
    for _,r in pairs(D.NetworkMetrics) do
        rows[#rows+1]={direction=r.direction,name=r.name,messages=r.messages,bits=r.bits,peak=r.peak}
    end
    table.sort(rows,function(a,b)
        if a.bits~=b.bits then return a.bits>b.bits end
        if a.direction~=b.direction then return a.direction<b.direction end
        return a.name<b.name
    end)
    return rows
end

-- Aggregate public engine class names; no arbitrary entity table inspection.
function D.EntityCounts(entities, getClass)
    assert(type(entities)=="table" and type(getClass)=="function","expected entity list and class reader")
    local counts,rows={},{}
    for _,entity in ipairs(entities) do
        local class=getClass(entity)
        if type(class)=="string" and #class>0 then counts[class]=(counts[class] or 0)+1 end
    end
    for class,count in pairs(counts) do rows[#rows+1]={class=class,count=count} end
    table.sort(rows,function(a,b)
        if a.count==b.count then return a.class<b.class end
        return a.count>b.count
    end)
    return rows
end
