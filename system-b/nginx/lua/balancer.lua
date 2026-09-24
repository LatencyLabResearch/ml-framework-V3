local balancer = require("ngx.balancer")
local cjson = require("cjson.safe")

local shared = ngx.shared.autoscaler

-- ================================================================
-- Get next Round-Robin index
-- ================================================================

local idx = shared:incr("rr_index", 1, 0)

-- ================================================================
-- Read active backend pool
-- ================================================================

local pool_json = shared:get("active_pool")

-- ================================================================
-- Fallback pool
--
-- System B always has instance1 + instance2 as its base pool.
-- ================================================================

if not pool_json then
    pool_json = [[
        [
            {
                "id": "instance1",
                "host": "instance1",
                "port": 3001
            },
            {
                "id": "instance2",
                "host": "instance2",
                "port": 3002
            }
        ]
    ]]
end

-- ================================================================
-- Decode JSON
-- ================================================================

local pool = cjson.decode(pool_json)

if not pool or #pool == 0 then
    ngx.log(ngx.ERR, "[balancer] empty backend pool")
    return ngx.exit(503)
end

-- ================================================================
-- Select backend using Round Robin
-- ================================================================

local peer = pool[(idx % #pool) + 1]

if not peer or not peer.host or not peer.port then
    ngx.log(ngx.ERR, "[balancer] invalid backend peer")
    return ngx.exit(502)
end

-- ================================================================
-- Set selected backend
-- ================================================================

local ok, err = balancer.set_current_peer(
    peer.host,
    peer.port
)

if not ok then
    ngx.log(
        ngx.ERR,
        "[balancer] set_current_peer failed: ",
        err
    )

    return ngx.exit(502)
end