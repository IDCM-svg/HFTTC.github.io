local js = require "js"
local G = js.global

local W, H = 960, 600
local GRAVITY = 1900
local MOVE = 270
local ACCEL = 2400
local JUMP = -650

math.randomseed(20261208)

-- Reimu dark/retro palette (matches the blog in dark mode)
local COL = {
  fire = '#ff7a5c',
  water = '#5aa9e8',
  acid = '#7cc47f',
  gold = '#d9b25b',
  text = '#c9c9c9',
  muted = '#8e8888',
  platform = '#2b2f36',
  panel = '#272b30',
  border = 'rgba(255,78,78,0.38)',
  border_soft = 'rgba(255,78,78,0.22)'
}

local stars = {}
for i = 1, 64 do
  stars[i] = {
    x = math.random() * W,
    y = math.random() * H,
    r = 0.5 + math.random() * 1.4,
    p = math.random() * math.pi * 2
  }
end

local LEVELS = {
  {
    key = 'PWN', name = '栈上迷城', accent = '#ff5252',
    bg1 = '#26232a', bg2 = '#1b1b21',
    hint = '先找到高台上的宝剑，再击败小恶魔拿 KEY',
    spawn = {x = 80, y = 506},
    platforms = {
      {x = 0, y = 540, w = 960, h = 60},
      {x = 400, y = 450, w = 120, h = 16}
    },
    hazards = {
      {x = 300, y = 520, w = 100, h = 20, type = 'fire'},
      {x = 520, y = 520, w = 100, h = 20, type = 'water'},
      {x = 760, y = 520, w = 60, h = 20, type = 'spike'}
    },
    sword = {x = 440, y = 420},
    portal = {x = 900, y = 468, w = 40, h = 72},
    gems = {{x = 240, y = 510}, {x = 470, y = 510}, {x = 720, y = 510}},
    demon = {x = 760, y = 200, speed = 45, hp = 2},
    decor = {{'0xdeadbeef', 90, 120, 20}, {'AAAAAAAA', 700, 160, 18}, {'ret2win', 740, 250, 16}}
  },
  {
    key = 'RE', name = '反汇编回廊', accent = '#b08cdf',
    bg1 = '#242333', bg2 = '#1a1926',
    hint = '激光扫过时再跳；宝剑在右侧高台',
    spawn = {x = 60, y = 506},
    platforms = {
      {x = 0, y = 540, w = 960, h = 60},
      {x = 180, y = 450, w = 100, h = 16},
      {x = 320, y = 370, w = 100, h = 16},
      {x = 460, y = 450, w = 100, h = 16},
      {x = 600, y = 370, w = 100, h = 16},
      {x = 740, y = 450, w = 100, h = 16}
    },
    hazards = {
      {x = 220, y = 520, w = 80, h = 20, type = 'fire'},
      {x = 340, y = 520, w = 60, h = 20, type = 'spike'},
      {x = 440, y = 520, w = 80, h = 20, type = 'water'},
      {x = 620, y = 520, w = 60, h = 20, type = 'spike'},
      {x = 700, y = 520, w = 60, h = 20, type = 'fire'},
      {x = 400, y = 410, w = 300, h = 6, type = 'laser', period = 2.6, duty = 0.35, phase = 0.3}
    },
    sword = {x = 650, y = 340},
    portal = {x = 880, y = 468, w = 40, h = 72},
    gems = {{x = 200, y = 420}, {x = 500, y = 420}, {x = 780, y = 420}},
    demon = {x = 820, y = 180, speed = 55, hp = 2},
    decor = {{'push rbp', 80, 130, 18}, {'jmp rax', 740, 190, 18}, {'0x401000', 110, 250, 16}}
  },
  {
    key = 'IoT', name = '固件熔炉', accent = '#5fc7bb',
    bg1 = '#1f2a2a', bg2 = '#182022',
    hint = '宝剑在会塌的平台上，拿到就快走',
    spawn = {x = 60, y = 506},
    platforms = {
      {x = 0, y = 540, w = 180, h = 60},
      {x = 800, y = 540, w = 160, h = 60},
      {x = 140, y = 450, w = 90, h = 16},
      {x = 280, y = 380, w = 110, h = 16},
      {x = 420, y = 450, w = 90, h = 16, crumble = true},
      {x = 560, y = 350, w = 90, h = 16, crumble = true},
      {x = 640, y = 420, w = 90, h = 16, move = {axis = 'y', range = 50, period = 2.6}},
      {x = 740, y = 450, w = 80, h = 16}
    },
    hazards = {
      {x = 180, y = 540, w = 620, h = 60, type = 'acid'},
      {x = 310, y = 368, w = 40, h = 12, type = 'spike'}
    },
    sword = {x = 600, y = 320},
    portal = {x = 880, y = 468, w = 40, h = 72},
    gems = {{x = 220, y = 420}, {x = 590, y = 320}, {x = 760, y = 420}},
    demon = {x = 760, y = 180, speed = 60, hp = 3},
    decor = {{'UART0', 80, 140, 18}, {'SPI / I2C', 690, 210, 16}, {'0x1F', 790, 120, 20}}
  },
  {
    key = 'Android', name = 'Dalvik 沼泽', accent = '#8bd39a',
    bg1 = '#1f2a22', bg2 = '#171f19',
    hint = '小恶魔醒了；宝剑在尖刺后面',
    spawn = {x = 60, y = 506},
    platforms = {
      {x = 0, y = 540, w = 960, h = 60},
      {x = 140, y = 450, w = 110, h = 16},
      {x = 300, y = 370, w = 110, h = 16},
      {x = 460, y = 290, w = 110, h = 16},
      {x = 620, y = 370, w = 110, h = 16},
      {x = 780, y = 290, w = 110, h = 16}
    },
    hazards = {
      {x = 220, y = 520, w = 100, h = 20, type = 'fire'},
      {x = 420, y = 520, w = 100, h = 20, type = 'water'},
      {x = 640, y = 520, w = 100, h = 20, type = 'acid'},
      {x = 330, y = 358, w = 30, h = 12, type = 'spike'},
      {x = 800, y = 278, w = 30, h = 12, type = 'spike'},
      {x = 450, y = 250, w = 6, h = 290, type = 'laser', period = 2.4, duty = 0.45, phase = 0.2},
      {x = 580, y = 370, w = 180, h = 6, type = 'laser', period = 3.0, duty = 0.4, phase = 1.2}
    },
    sword = {x = 845, y = 260},
    portal = {x = 850, y = 218, w = 40, h = 72},
    gems = {{x = 180, y = 420}, {x = 500, y = 260}, {x = 660, y = 340}},
    demon = {x = 850, y = 120, speed = 65, hp = 3},
    decor = {{'classes.dex', 80, 130, 18}, {'smali', 760, 200, 18}, {'Dalvik', 700, 120, 16}}
  },
  {
    key = 'Web', name = '注入之网', accent = '#e0a26a',
    bg1 = '#2a241e', bg2 = '#1e1a15',
    hint = '激光和尖刺；宝剑在最右上',
    spawn = {x = 40, y = 506},
    platforms = {
      {x = 0, y = 540, w = 960, h = 60},
      {x = 100, y = 450, w = 90, h = 16},
      {x = 240, y = 370, w = 90, h = 16},
      {x = 380, y = 450, w = 100, h = 16},
      {x = 520, y = 370, w = 90, h = 16},
      {x = 660, y = 450, w = 100, h = 16},
      {x = 800, y = 370, w = 90, h = 16}
    },
    hazards = {
      {x = 160, y = 520, w = 80, h = 20, type = 'fire'},
      {x = 300, y = 520, w = 80, h = 20, type = 'water'},
      {x = 440, y = 520, w = 80, h = 20, type = 'acid'},
      {x = 580, y = 520, w = 80, h = 20, type = 'fire'},
      {x = 720, y = 520, w = 80, h = 20, type = 'water'},
      {x = 400, y = 438, w = 40, h = 12, type = 'spike'},
      {x = 680, y = 438, w = 40, h = 12, type = 'spike'},
      {x = 200, y = 410, w = 500, h = 6, type = 'laser', period = 2.2, duty = 0.35, phase = 0.5}
    },
    sword = {x = 560, y = 340},
    portal = {x = 850, y = 298, w = 40, h = 72},
    gems = {{x = 140, y = 420}, {x = 460, y = 420}, {x = 740, y = 420}},
    demon = {x = 90, y = 120, speed = 75, hp = 3},
    decor = {{'GET /flag', 80, 130, 18}, {'SELECT *', 690, 180, 16}, {'<script>', 740, 120, 18}}
  },
  {
    key = 'Misc', name = '隐写迷宫', accent = '#e59ab8',
    bg1 = '#2a2028', bg2 = '#1e181d',
    hint = '会塌的平台 + 激光；宝剑在最高处',
    spawn = {x = 60, y = 506},
    platforms = {
      {x = 0, y = 540, w = 180, h = 60},
      {x = 800, y = 540, w = 160, h = 60},
      {x = 150, y = 450, w = 80, h = 16, crumble = true},
      {x = 290, y = 380, w = 80, h = 16},
      {x = 430, y = 450, w = 80, h = 16, crumble = true},
      {x = 570, y = 320, w = 80, h = 16},
      {x = 650, y = 420, w = 80, h = 16, move = {axis = 'x', range = 70, period = 3.0}},
      {x = 760, y = 450, w = 80, h = 16}
    },
    hazards = {
      {x = 180, y = 540, w = 620, h = 60, type = 'acid'},
      {x = 520, y = 260, w = 6, h = 280, type = 'laser', period = 2.8, duty = 0.4, phase = 0.8}
    },
    sword = {x = 600, y = 290},
    portal = {x = 880, y = 468, w = 40, h = 72},
    gems = {{x = 190, y = 420}, {x = 610, y = 290}, {x = 790, y = 420}},
    demon = {x = 850, y = 110, speed = 85, hp = 3},
    decor = {{'base64', 80, 140, 18}, {'stego?', 750, 200, 18}, {'???', 700, 120, 20}}
  },
  {
    key = 'Crypto', name = '密文圣殿', accent = '#e0c06a',
    bg1 = '#2a271d', bg2 = '#1e1c14',
    hint = '上下移动的平台 + 追兵；宝剑在中间高台',
    spawn = {x = 20, y = 506},
    platforms = {
      {x = 0, y = 540, w = 160, h = 60},
      {x = 800, y = 540, w = 160, h = 60},
      {x = 140, y = 450, w = 80, h = 16},
      {x = 280, y = 420, w = 90, h = 16, move = {axis = 'x', range = 90, period = 3.2}},
      {x = 440, y = 350, w = 90, h = 16},
      {x = 580, y = 430, w = 90, h = 16, move = {axis = 'y', range = 50, period = 2.4}},
      {x = 700, y = 450, w = 80, h = 16, crumble = true}
    },
    hazards = {
      {x = 160, y = 540, w = 640, h = 60, type = 'acid'},
      {x = 500, y = 338, w = 25, h = 12, type = 'spike'},
      {x = 520, y = 280, w = 6, h = 260, type = 'laser', period = 2.6, duty = 0.4, phase = 0.2},
      {x = 650, y = 380, w = 150, h = 6, type = 'laser', period = 3.0, duty = 0.4, phase = 1.4}
    },
    sword = {x = 470, y = 320},
    portal = {x = 860, y = 468, w = 40, h = 72},
    gems = {{x = 220, y = 420}, {x = 470, y = 320}, {x = 780, y = 500}},
    demon = {x = 110, y = 110, speed = 95, hp = 4},
    decor = {{'AES-128', 80, 130, 18}, {'XOR', 760, 200, 18}, {'RSA', 700, 120, 20}}
  },
  {
    key = 'OSINT', name = '情报之巅', accent = '#8ab8e8',
    bg1 = '#1f2530', bg2 = '#171c24',
    hint = '酸液在涨；宝剑在尖刺后面',
    spawn = {x = 20, y = 506},
    platforms = {
      {x = 0, y = 540, w = 160, h = 60},
      {x = 800, y = 540, w = 160, h = 60},
      {x = 140, y = 450, w = 80, h = 16},
      {x = 280, y = 430, w = 90, h = 16, move = {axis = 'x', range = 80, period = 3.0}},
      {x = 420, y = 350, w = 90, h = 16},
      {x = 560, y = 420, w = 90, h = 16, move = {axis = 'y', range = 40, period = 2.4}},
      {x = 680, y = 360, w = 80, h = 16},
      {x = 780, y = 450, w = 80, h = 16, crumble = true}
    },
    hazards = {
      {x = 160, y = 540, w = 640, h = 60, type = 'acid'},
      {x = 60, y = 520, w = 70, h = 20, type = 'fire'},
      {x = 800, y = 520, w = 50, h = 20, type = 'water'},
      {x = 430, y = 338, w = 35, h = 12, type = 'spike'},
      {x = 520, y = 260, w = 6, h = 280, type = 'laser', period = 2.4, duty = 0.4, phase = 1.0}
    },
    rise = {x = 160, w = 480, start_y = 600, speed = 12, min_y = 420, delay = 4},
    sword = {x = 490, y = 320},
    portal = {x = 890, y = 468, w = 40, h = 72},
    gems = {{x = 180, y = 420}, {x = 490, y = 320}, {x = 770, y = 420}},
    demon = {x = 850, y = 110, speed = 100, hp = 4},
    decor = {{'WHOIS', 80, 130, 18}, {'archive.org', 690, 200, 16}, {'42.1.2.3', 740, 120, 18}}
  }
}


local function make_ext(opts)
  opts = opts or {}
  local p = {
    {x = 960, y = 540, w = 960, h = 60},
    {x = 1040, y = 450, w = 120, h = 16},
    {x = 1200, y = 370, w = 120, h = 16},
    {x = 1380, y = 450, w = 120, h = 16},
    {x = 1560, y = 370, w = 120, h = 16},
    -- vertical lifts
    {x = 960, y = 412, w = 80, h = 14, move = {axis = 'y', range = 128, period = 3.8, phase = 0.1}},
    {x = 1720, y = 440, w = 80, h = 14, move = {axis = 'y', range = 100, period = 3.2, phase = 0.55}},
    -- horizontal shuttles
    {x = 1200, y = 230, w = 90, h = 14, move = {axis = 'x', range = 170, period = 4.2, phase = 0.2}},
    {x = 1400, y = 330, w = 90, h = 14, move = {axis = 'x', range = 100, period = 3.0, phase = 0.9}},
    -- upper ledges reached by the lifts / shuttles
    {x = 1080, y = 280, w = 110, h = 14},
    {x = 1400, y = 250, w = 110, h = 14},
    {x = 1600, y = 270, w = 110, h = 14}
  }
  for _, v in ipairs(opts.platforms or {}) do
    p[#p + 1] = v
  end

  local h = {
    {x = 1100, y = 520, w = 80, h = 20, type = 'fire'},
    {x = 1280, y = 520, w = 80, h = 20, type = 'water'},
    {x = 1450, y = 520, w = 80, h = 20, type = 'acid'},
    {x = 1650, y = 520, w = 60, h = 20, type = 'spike'},
    {x = 1230, y = 358, w = 40, h = 12, type = 'spike'}
  }
  for _, v in ipairs(opts.hazards or {}) do
    h[#h + 1] = v
  end

  local gems = {
    {x = 1080, y = 420}, {x = 1420, y = 420}, {x = 1760, y = 420},
    {x = 1125, y = 235}, {x = 1455, y = 195}, {x = 1655, y = 225},
    {x = 1760, y = 285}
  }
  for _, v in ipairs(opts.gems or {}) do
    gems[#gems + 1] = v
  end

  local decor = {
    {'CHECKPOINT', 1040, 120, 14},
    {'0x960', 1180, 160, 16},
    {'SECTION 2', 1380, 110, 14},
    {'KEY?', 1660, 200, 16}
  }
  for _, v in ipairs(opts.decor or {}) do
    decor[#decor + 1] = v
  end

  return {
    world_w = 1920,
    checkpoint = {x = 980, y = 506},
    platforms = p,
    hazards = h,
    gems = gems,
    sword = {x = 1620, y = 340},
    demon = opts.demon or {x = 1780, y = 180, speed = 60, hp = 2},
    portal = {x = 1860, y = 468, w = 40, h = 72},
    decor = decor
  }
end

local EXTENSIONS = {
  PWN = make_ext({
    demon = {x = 1780, y = 180, speed = 50, hp = 2}
  }),
  RE = make_ext({
    hazards = {{x = 1050, y = 410, w = 450, h = 6, type = 'laser', period = 2.6, duty = 0.35, phase = 0.3}},
    demon = {x = 1780, y = 180, speed = 60, hp = 2}
  }),
  IoT = make_ext({
    platforms = {{x = 1320, y = 300, w = 80, h = 16, crumble = true}},
    hazards = {{x = 1520, y = 250, w = 6, h = 290, type = 'laser', period = 2.4, duty = 0.4, phase = 0.6}},
    demon = {x = 1780, y = 180, speed = 65, hp = 3}
  }),
  Android = make_ext({
    hazards = {
      {x = 1520, y = 250, w = 6, h = 290, type = 'laser', period = 2.4, duty = 0.45, phase = 0.2},
      {x = 1080, y = 410, w = 420, h = 6, type = 'laser', period = 2.8, duty = 0.35, phase = 1.1},
      {x = 1580, y = 358, w = 30, h = 12, type = 'spike'}
    },
    demon = {x = 1780, y = 180, speed = 70, hp = 3}
  }),
  Web = make_ext({
    hazards = {
      {x = 1050, y = 410, w = 500, h = 6, type = 'laser', period = 2.2, duty = 0.35, phase = 0.5},
      {x = 1580, y = 358, w = 30, h = 12, type = 'spike'}
    },
    demon = {x = 1780, y = 180, speed = 75, hp = 3}
  }),
  Misc = make_ext({
    platforms = {{x = 1400, y = 280, w = 80, h = 16, crumble = true}},
    hazards = {
      {x = 1520, y = 260, w = 6, h = 280, type = 'laser', period = 2.8, duty = 0.4, phase = 0.8},
      {x = 1580, y = 358, w = 30, h = 12, type = 'spike'}
    },
    demon = {x = 1780, y = 180, speed = 85, hp = 3}
  }),
  Crypto = make_ext({
    platforms = {{x = 1320, y = 300, w = 80, h = 16, crumble = true}},
    hazards = {
      {x = 1520, y = 250, w = 6, h = 290, type = 'laser', period = 2.6, duty = 0.4, phase = 0.2},
      {x = 1080, y = 410, w = 420, h = 6, type = 'laser', period = 3.0, duty = 0.35, phase = 1.4},
      {x = 1580, y = 358, w = 30, h = 12, type = 'spike'}
    },
    demon = {x = 1780, y = 180, speed = 95, hp = 4}
  }),
  OSINT = make_ext({
    platforms = {{x = 1220, y = 300, w = 80, h = 16, move = {axis = 'x', range = 40, period = 2.6}}},
    hazards = {
      {x = 1520, y = 250, w = 6, h = 290, type = 'laser', period = 2.4, duty = 0.4, phase = 1.0},
      {x = 1080, y = 410, w = 420, h = 6, type = 'laser', period = 2.8, duty = 0.35, phase = 0.4},
      {x = 1580, y = 358, w = 30, h = 12, type = 'spike'}
    },
    demon = {x = 1780, y = 180, speed = 100, hp = 4}
  })
}


local level
local level_index = 1
local selected_level = 1
local platforms = {}
local hazards = {}
local gems = {}
local sword_item
local key_item
local portal
local hero
local has_sword = false
local has_key = false
local hp = 3
local max_hp = 3
local invuln = 0
local attack_timer = 0
local attack_cooldown = 0
local mode = 'title'
local intro_timer = 0
local clear_timer = 0
local deaths = 0
local score = 0
local run_time = 0
local clock = 0
local particles = {}
local popups = {}
local prev = {}
local shake = 0
local hurt_flash = 0
local fade_in = 0
local rise_y = nil
local rise_time = 0
local demon = nil
local cam_x = 0
local respawn_point = {x = 0, y = 0}
local checkpoint_active = false
local checkpoint = nil
local current_sword = nil
local current_demon = nil
local current_portal = nil
local decor_items = {}

local function rgba(hex, alpha)
  local r = tonumber(hex:sub(2, 3), 16) or 255
  local g = tonumber(hex:sub(4, 5), 16) or 255
  local b = tonumber(hex:sub(6, 7), 16) or 255
  return string.format('rgba(%d,%d,%d,%.2f)', r, g, b, alpha)
end

local function overlaps(a, b)
  return a.x < b.x + b.w and a.x + a.w > b.x and a.y < b.y + b.h and a.y + a.h > b.y
end

local function pressed(name)
  local now = G:game_input(name)
  local was = prev[name]
  prev[name] = now
  return now and not was
end

local function burst(x, y, color, count)
  for i = 1, count do
    particles[#particles + 1] = {
      x = x, y = y,
      vx = (math.random() - 0.5) * 220,
      vy = (math.random() - 0.5) * 220 - 60,
      life = 0.45 + math.random() * 0.45,
      max_life = 0.9,
      color = color
    }
  end
end

local function update_particles(dt)
  for i = #particles, 1, -1 do
    local p = particles[i]
    p.life = p.life - dt
    if p.life <= 0 then
      table.remove(particles, i)
    else
      p.x = p.x + p.vx * dt
      p.y = p.y + p.vy * dt
      p.vy = p.vy + 320 * dt
    end
  end
end

local function draw_particles()
  for _, p in ipairs(particles) do
    local alpha = math.max(0, p.life / p.max_life)
    G:game_circle(p.x, p.y, 3 * alpha + 1, rgba(p.color, alpha))
  end
end

local function dust(x, y, count)
  for i = 1, count do
    particles[#particles + 1] = {
      x = x + (math.random() - 0.5) * 20,
      y = y + (math.random() - 0.5) * 5,
      vx = (math.random() - 0.5) * 80,
      vy = -25 - math.random() * 45,
      life = 0.22 + math.random() * 0.22,
      max_life = 0.45,
      color = '#9a9296'
    }
  end
end

local function add_popup(text, x, y, color)
  popups[#popups + 1] = {
    text = text, x = x, y = y, life = 0.9, max_life = 0.9, color = color or '#d9b25b'
  }
end

local function update_popups(dt)
  for i = #popups, 1, -1 do
    local p = popups[i]
    p.life = p.life - dt
    p.y = p.y - 34 * dt
    if p.life <= 0 then
      table.remove(popups, i)
    end
  end
end

local function draw_popups()
  for _, p in ipairs(popups) do
    local a = math.min(1, p.life / 0.35)
    G:game_text(p.text, p.x, p.y, 14, rgba(p.color, a), 'center')
  end
end

local function clone_platform(p)
  local c = {x = p.x, y = p.y, w = p.w, h = p.h}
  if p.move then
    c.base_x = p.x
    c.base_y = p.y
    c.move = p.move
    c.dx = 0
    c.dy = 0
  end
  c.crumble = p.crumble or false
  c.solid = true
  c.triggered = false
  c.timer = 0.65
  c.respawn = 2.2
  return c
end

local function clamp_cam(x)
  local maxc = math.max(0, (level.world_w or W) - W)
  if x < 0 then
    x = 0
  elseif x > maxc then
    x = maxc
  end
  return x
end

local function place_hero()
  hero.x = respawn_point.x
  hero.y = respawn_point.y
  hero.w = 28
  hero.h = 34
  hero.vx = 0
  hero.vy = 0
  hero.on_ground = false
  hero.ground_index = nil
  hero.jump_held = false
  hero.squash = 0
  hero.form = 'fire'
  hero.facing = 1
  cam_x = clamp_cam(hero.x + hero.w / 2 - W / 2)
end

local function reset_level_state()
  hp = max_hp
  invuln = 0
  has_sword = false
  has_key = false
  sword_item = {x = current_sword.x, y = current_sword.y, taken = false}
  key_item = nil
  attack_timer = 0
  attack_cooldown = 0
  respawn_point = {x = level.spawn.x, y = level.spawn.y}
  checkpoint_active = false
  place_hero()

  if level.rise then
    rise_y = level.rise.start_y
    rise_time = 0
  end
  if demon and current_demon then
    demon.x = current_demon.x
    demon.y = current_demon.y
    demon.phase = 0
    demon.hp = demon.max_hp
  end
end

local function load_level(index)
  if index > #LEVELS then
    mode = 'win'
    return
  end

  level_index = index
  level = LEVELS[index]
  local ext = EXTENSIONS[level.key] or {}
  level.world_w = ext.world_w or level.world_w or W
  checkpoint = ext.checkpoint or level.checkpoint
  current_sword = ext.sword or level.sword
  current_demon = ext.demon or level.demon
  current_portal = ext.portal or level.portal

  decor_items = {}
  for _, d in ipairs(level.decor or {}) do
    decor_items[#decor_items + 1] = d
  end
  for _, d in ipairs(ext.decor or {}) do
    decor_items[#decor_items + 1] = d
  end

  platforms = {}
  hazards = {}
  gems = {}

  for _, p in ipairs(level.platforms or {}) do
    platforms[#platforms + 1] = clone_platform(p)
  end
  for _, p in ipairs(ext.platforms or {}) do
    platforms[#platforms + 1] = clone_platform(p)
  end
  for _, h in ipairs(level.hazards or {}) do
    hazards[#hazards + 1] = {x = h.x, y = h.y, w = h.w, h = h.h, type = h.type, period = h.period, duty = h.duty, phase = h.phase}
  end
  for _, h in ipairs(ext.hazards or {}) do
    hazards[#hazards + 1] = {x = h.x, y = h.y, w = h.w, h = h.h, type = h.type, period = h.period, duty = h.duty, phase = h.phase}
  end
  for _, g in ipairs(level.gems or {}) do
    gems[#gems + 1] = {x = g.x, y = g.y, taken = false}
  end
  for _, g in ipairs(ext.gems or {}) do
    gems[#gems + 1] = {x = g.x, y = g.y, taken = false}
  end

  portal = {x = current_portal.x, y = current_portal.y, w = current_portal.w, h = current_portal.h}
  hero = {w = 28, h = 34}
  demon = nil
  if current_demon then
    local dhp = current_demon.hp or 2
    demon = {x = current_demon.x, y = current_demon.y, speed = current_demon.speed or 80, phase = 0, hp = dhp, max_hp = dhp, flash = 0}
  end
  rise_y = nil
  rise_time = 0
  if level.rise then
    rise_y = level.rise.start_y
  end
  cam_x = 0
  reset_level_state()

  particles = {}
  popups = {}
  shake = 0
  hurt_flash = 0
  fade_in = 0.5
  intro_timer = 2.0
  clear_timer = 0
  mode = 'play'
end

local function start_game()
  score = 0
  deaths = 0
  run_time = 0
  particles = {}
  load_level(selected_level)
end

local function update_platforms(dt)
  for _, p in ipairs(platforms) do
    if p.crumble then
      if p.solid and p.triggered then
        p.timer = p.timer - dt
        if p.timer <= 0 then
          p.solid = false
          p.respawn = 2.2
        end
      elseif not p.solid then
        p.respawn = p.respawn - dt
        if p.respawn <= 0 then
          p.solid = true
          p.triggered = false
          p.timer = 0.65
        end
      end
    end
    if p.move then
      local t = clock * (2 * math.pi / p.move.period) + (p.move.phase or 0)
      local nx = p.base_x
      local ny = p.base_y
      if p.move.axis == 'x' then
        nx = nx + math.sin(t) * p.move.range
      else
        ny = ny + math.sin(t) * p.move.range
      end
      p.dx = nx - p.x
      p.dy = ny - p.y
      p.x = nx
      p.y = ny
    else
      p.dx = 0
      p.dy = 0
    end
  end
end

local function move_hero(dt)
  if hero.on_ground and hero.ground_index then
    local gp = platforms[hero.ground_index]
    if gp then
      hero.x = hero.x + (gp.dx or 0)
      hero.y = hero.y + (gp.dy or 0)
      if gp.move then
        -- stay glued to the lift top instead of re-landing every frame
        hero.y = gp.y - hero.h
      end
    end
  end

  hero.x = hero.x + hero.vx * dt
  for _, p in ipairs(platforms) do
    -- moving platforms are one-way: never block sideways, so the hero cannot
    -- get pinched between a shuttle and a static ledge
    if p.solid ~= false and not p.move and overlaps(hero, p) then
      if hero.vx > 0 then
        hero.x = p.x - hero.w
      elseif hero.vx < 0 then
        hero.x = p.x + p.w
      end
      hero.vx = 0
    end
  end

  hero.on_ground = false
  hero.ground_index = nil
  local prev_bottom = hero.y + hero.h
  hero.y = hero.y + hero.vy * dt
  for i, p in ipairs(platforms) do
    if p.solid ~= false and overlaps(hero, p) then
      if hero.vy > 0 then
        if p.move then
          -- only land if the feet were at/above the top: a descending lift
          -- passes through instead of scooping the hero up
          if prev_bottom > p.y + 12 then
            goto continue
          end
        end
        hero.y = p.y - hero.h
        hero.vy = 0
        hero.on_ground = true
        hero.ground_index = i
        if p.crumble then
          p.triggered = true
          p.timer = 0.65
        end
      elseif hero.vy < 0 and not p.move then
        hero.y = p.y + p.h
        hero.vy = 0
      end
    end
    ::continue::
  end
end

local function vulnerable(h)
  if h.type == 'acid' or h.type == 'spike' then
    return true
  end
  if h.type == 'laser' then
    return h.active == true
  end
  if hero.form == 'fire' and h.type == 'water' then
    return true
  end
  if hero.form == 'water' and h.type == 'fire' then
    return true
  end
  return false
end

local function damage(source)
  if invuln > 0 then
    return
  end
  hp = hp - 1
  invuln = 1.2
  shake = 7
  hurt_flash = 0.35
  burst(hero.x + hero.w / 2, hero.y + hero.h / 2, '#ff8a9a', 16)

  if hp <= 0 then
    deaths = deaths + 1
    load_level(level_index)
    return
  end

  if source == 'demon' and demon then
    local dir = (hero.x + hero.w / 2 < demon.x) and -1 or 1
    hero.vx = dir * 340
    hero.vy = -380
    hero.on_ground = false
  else
    place_hero()
  end
end

local function check_hazards()
  for _, h in ipairs(hazards) do
    if overlaps(hero, h) and vulnerable(h) then
      damage('hazard')
      return false
    end
  end

  if level.rise and rise_y then
    local r = level.rise
    local acid = {x = r.x, y = rise_y, w = r.w, h = H - rise_y}
    if overlaps(hero, acid) then
      damage('rise')
      return false
    end
  end

  if demon then
    local hx = hero.x + hero.w / 2
    local hy = hero.y + hero.h / 2
    if math.abs(demon.x - hx) < 22 and math.abs(demon.y - hy) < 26 then
      damage('demon')
      return false
    end
  end

  if hero.y > H + 80 then
    damage('fall')
    return false
  end
  return true
end

local function check_items()
  if sword_item and not sword_item.taken then
    local dx = hero.x + hero.w / 2 - sword_item.x
    local dy = hero.y + hero.h / 2 - sword_item.y
    if dx * dx + dy * dy < 32 * 32 then
      sword_item.taken = true
      has_sword = true
      burst(sword_item.x, sword_item.y, COL.gold, 22)
      add_popup('SWORD', sword_item.x, sword_item.y - 26, '#ffe6a6')
    end
  end

  if key_item and not key_item.taken then
    local dx = hero.x + hero.w / 2 - key_item.x
    local dy = hero.y + hero.h / 2 - key_item.y
    if dx * dx + dy * dy < 30 * 30 then
      key_item.taken = true
      has_key = true
      burst(key_item.x, key_item.y, COL.gold, 20)
      add_popup('KEY', key_item.x, key_item.y - 24, '#ffe6a6')
    end
  end

  if checkpoint and not checkpoint_active then
    local cp = checkpoint
    if math.abs(hero.x + hero.w / 2 - cp.x) < 34 and math.abs(hero.y - cp.y) < 34 then
      checkpoint_active = true
      respawn_point = {x = cp.x, y = cp.y}
      burst(cp.x, cp.y + 34, COL.gold, 16)
      add_popup('CHECKPOINT', cp.x, cp.y - 30, '#ffe6a6')
    end
  end

  for _, g in ipairs(gems) do
    if not g.taken
      and math.abs(hero.x + hero.w / 2 - g.x) < 20
      and math.abs(hero.y + hero.h / 2 - g.y) < 24 then
      g.taken = true
      score = score + 1
      burst(g.x, g.y, COL.gold, 10)
      add_popup('+1', g.x, g.y - 16, '#ffe6a6')
    end
  end

  if has_key and overlaps(hero, portal) then
    mode = 'clear'
    clear_timer = 1.5
    burst(portal.x + portal.w / 2, portal.y + portal.h / 2, COL.gold, 30)
  end
end

local update_hero

local function update_demon(dt)
  if not demon then
    return
  end
  local hx = hero.x + hero.w / 2
  local hy = hero.y + hero.h / 2
  local dx = hx - demon.x
  local dy = hy - demon.y
  local dist = math.sqrt(dx * dx + dy * dy)
  if dist < 0.001 then
    dist = 0.001
  end
  local speed = demon.speed or 80
  demon.x = demon.x + dx / dist * speed * dt
  demon.y = demon.y + dy / dist * speed * dt
  demon.phase = demon.phase + dt
  if demon.flash and demon.flash > 0 then
    demon.flash = math.max(0, demon.flash - dt)
  end
end

local function update_camera(dt)
  if not level then
    return
  end
  local target = clamp_cam(hero.x + hero.w / 2 - W / 2)
  cam_x = cam_x + (target - cam_x) * math.min(1, dt * 6)
end

local function update(dt)
  run_time = run_time + dt
  if shake > 0 then
    shake = math.max(0, shake - dt * 26)
  end
  if hurt_flash > 0 then
    hurt_flash = math.max(0, hurt_flash - dt)
  end

  for _, h in ipairs(hazards) do
    if h.type == 'laser' then
      local period = h.period or 2.4
      local t = (clock + (h.phase or 0)) % period
      h.active = t < period * (h.duty or 0.5)
    end
  end

  if level.rise and rise_y then
    rise_time = rise_time + dt
    if rise_time > (level.rise.delay or 0) then
      rise_y = math.max(level.rise.min_y or 0, rise_y - (level.rise.speed or 10) * dt)
    end
  end

  if key_item and not key_item.taken then
    local kx = hero.x + hero.w / 2
    local ky = hero.y + hero.h / 2
    local dx = kx - key_item.x
    local dy = ky - key_item.y
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist > 1 then
      local speed = 140
      key_item.x = key_item.x + dx / dist * speed * dt
      key_item.y = key_item.y + dy / dist * speed * dt
    end
  end

  update_platforms(dt)
  update_demon(dt)
  update_hero(dt)
  update_camera(dt)
  if not check_hazards() then
    return
  end
  check_items()
  update_particles(dt)
  update_popups(dt)
end

local function draw_stars()
  -- slow white dust, like the blog's default snow effect
  for _, s in ipairs(stars) do
    local py = (s.y + clock * (4 + s.r * 5)) % (H + 20) - 10
    local px = s.x + math.sin(clock * 0.5 + s.p) * 8
    local a = 0.18 + 0.12 * (0.5 + 0.5 * math.sin(clock * 0.9 + s.p))
    G:game_circle(px, py, s.r * 1.15, string.format('rgba(255,255,255,%.2f)', a))
  end
end

local function soft_disc(x, y, r, hex, alpha)
  G:game_circle(x, y, r, rgba(hex, alpha))
  G:game_circle(x, y, r * 0.72, rgba(hex, alpha * 1.35))
  G:game_circle(x, y, r * 0.44, rgba(hex, alpha * 1.7))
end

local function draw_bg()
  G:game_bg(level.bg1, level.bg2)
  -- distant parallax glows
  local par = (cam_x or 0) * 0.18
  for i = 1, 6 do
    local bx = ((i * 231) - par) % (W + 240) - 120
    local by = 120 + (i % 3) * 92
    soft_disc(bx, by, 66 + (i % 4) * 26, level.accent, 0.012)
  end
  local mx = ((760 - par * 0.5) % (W + 200)) - 100
  soft_disc(mx, 148, 92, level.accent, 0.016)
  draw_stars()
  for x = 0, W, 80 do
    G:game_line(x, 0, x, H, 'rgba(255,255,255,0.025)', 1)
  end
  for y = 0, H, 80 do
    G:game_line(0, y, W, y, 'rgba(255,255,255,0.018)', 1)
  end
  -- soft vignette bands
  for i = 1, 5 do
    local a = 0.045 * (6 - i) / 5
    local band = string.format('rgba(0,0,0,%.3f)', a)
    G:game_rect(0, (i - 1) * 6, W, 6, band)
    G:game_rect(0, H - i * 6, W, 6, band)
    G:game_rect((i - 1) * 7, 0, 7, H, band)
    G:game_rect(W - i * 7, 0, 7, H, band)
  end
end

local function draw_decor()
  for _, d in ipairs(decor_items) do
    G:game_text(d[1], d[2], d[3], d[4], rgba(level.accent, 0.09), 'left')
  end
end

local function draw_rails()
  for _, p in ipairs(platforms) do
    if p.move then
      local c = rgba(level.accent, 0.28)
      if p.move.axis == 'y' then
        local cx = p.base_x + p.w / 2
        local y0 = p.base_y - p.move.range
        local y1 = p.base_y + p.move.range
        for y = y0, y1 - 9, 20 do
          G:game_line(cx, y, cx, y + 10, c, 2)
        end
        G:game_line(cx - 12, y0, cx + 12, y0, c, 2)
        G:game_line(cx - 12, y1, cx + 12, y1, c, 2)
      else
        local cy = p.base_y + p.h / 2
        local x0 = p.base_x - p.move.range
        local x1 = p.base_x + p.move.range
        for x = x0, x1 - 9, 20 do
          G:game_line(x, cy, x + 10, cy, c, 2)
        end
        G:game_line(x0, cy - 12, x0, cy + 12, c, 2)
        G:game_line(x1, cy - 12, x1, cy + 12, c, 2)
      end
    end
  end
end

local function frame(x, y, w, h, color, t)
  G:game_line(x, y, x + w, y, color, t)
  G:game_line(x, y + h, x + w, y + h, color, t)
  G:game_line(x, y, x, y + h, color, t)
  G:game_line(x + w, y, x + w, y + h, color, t)
end

local function draw_platforms()
  for _, p in ipairs(platforms) do
    if p.crumble and not p.solid then
      G:game_rect(p.x, p.y, p.w, p.h, 'rgba(255,255,255,0.03)')
      frame(p.x, p.y, p.w, p.h, 'rgba(255,78,78,0.16)', 1)
    else
      local fill = COL.platform
      local border = COL.border
      if p.crumble then
        fill = '#332528'
        border = COL.border_soft
      elseif p.move then
        fill = '#30343c'
      end
      -- flat dark panel with the blog's double-line border
      G:game_rect(p.x, p.y, p.w, p.h, fill)
      frame(p.x, p.y, p.w, p.h, border, 1)
      frame(p.x - 4, p.y - 4, p.w + 8, p.h + 8, border, 1)
      G:game_line(p.x + 6, p.y + 2, p.x + p.w - 6, p.y + 2, 'rgba(255,255,255,0.05)', 1)
      G:game_line(p.x + 5, p.y + p.h - 2, p.x + p.w - 5, p.y + p.h - 2, rgba(level.accent, 0.22), 1)
      G:game_rect(p.x + 1, p.y + p.h - 4, p.w - 2, 2, 'rgba(0,0,0,0.20)')
      if p.move then
        local glyph = p.move.axis == 'y' and '↕' or '↔'
        G:game_text(glyph, p.x + p.w / 2, p.y + p.h / 2, 11, rgba(level.accent, 0.90), 'center')
      end
      if p.crumble then
        G:game_line(p.x + 8, p.y + 2, p.x + 14, p.y + p.h - 2, 'rgba(210,150,160,0.45)', 1)
        G:game_line(p.x + p.w - 12, p.y + 2, p.x + p.w - 18, p.y + p.h - 2, 'rgba(210,150,160,0.35)', 1)
      end
    end
  end
end

local function draw_hazards()
  local colors = {fire = '#ff8a3d', water = '#4f9fe0', acid = '#67b96c'}
  for _, h in ipairs(hazards) do
    if h.type == 'laser' then
      local c = h.active and '#ff5252' or '#4a5166'
      G:game_roundrect(h.x - 3, h.y - 3, h.w + 6, h.h + 6, 4, rgba(c, h.active and 0.24 or 0.06))
      G:game_rect(h.x, h.y, h.w, h.h, c)
      if h.active then
        G:game_line(h.x + h.w / 2, h.y, h.x + h.w / 2, h.y + h.h, 'rgba(255,255,255,0.35)', 1)
      end
      G:game_circle(h.x + h.w / 2, h.y, 4, c)
      G:game_circle(h.x + h.w / 2, h.y + h.h, 4, c)
    elseif h.type == 'spike' then
      local n = math.max(1, math.floor(h.w / 14))
      local step = h.w / n
      for i = 0, n - 1 do
        local x = h.x + i * step
        G:game_triangle(x, h.y + h.h, x + step / 2, h.y, x + step, h.y + h.h, '#c9d1e0')
        G:game_triangle(x + step / 2, h.y, x + step, h.y + h.h, x + step * 0.72, h.y + h.h, 'rgba(255,255,255,0.35)')
      end
      G:game_line(h.x, h.y + h.h, h.x + h.w, h.y + h.h, 'rgba(200,210,225,0.30)', 1)
    else
      local c = colors[h.type] or COL.acid
      G:game_roundrect(h.x - 2, h.y - 2, h.w + 4, h.h + 4, 9, rgba(c, 0.20))
      G:game_roundrect(h.x, h.y, h.w, h.h, 7, rgba(c, 0.90))
      G:game_line(h.x + 5, h.y + 2, h.x + h.w - 5, h.y + 2, 'rgba(255,255,255,0.28)', 1)
      for i = 1, 3 do
        local bx = h.x + h.w * (i / 4) + math.sin(clock * 2 + i) * 5
        local by = h.y + h.h / 2 + math.sin(clock * 3 + i) * 3
        G:game_circle(bx, by, 2.5, rgba(c, 0.95))
      end
      G:game_text(h.type:upper(), h.x + h.w / 2, h.y + h.h / 2, 10, 'rgba(25,18,20,0.62)', 'center')
    end
  end
end

local function draw_rise()
  if not level.rise or not rise_y then
    return
  end
  local r = level.rise
  G:game_rect(r.x, rise_y, r.w, H - rise_y, rgba(COL.acid, 0.52))
  G:game_line(r.x, rise_y, r.x + r.w, rise_y, rgba('#d7ffd9', 0.85), 3)
  for i = 1, 8 do
    local bx = r.x + (i / 9) * r.w + math.sin(clock * 2 + i) * 6
    local by = rise_y + 10 + math.sin(clock * 3 + i) * 4
    G:game_circle(bx, by, 3, rgba(COL.acid, 0.85))
  end
  G:game_text('ACID', r.x + r.w / 2, rise_y + 26, 12, 'rgba(0,0,0,0.42)', 'center')
end

local function draw_heart(x, y, size, color)
  G:game_circle(x - size * 0.35, y - size * 0.15, size * 0.42, color)
  G:game_circle(x + size * 0.35, y - size * 0.15, size * 0.42, color)
  G:game_triangle(x - size * 0.72, y - size * 0.05, x + size * 0.72, y - size * 0.05, x, y + size * 0.85, color)
end

local function draw_heart_outlined(x, y, size, color)
  draw_heart(x + 0.6, y + 1.2, size * 1.18, 'rgba(0,0,0,0.50)')
  draw_heart(x, y, size, color)
end

local function draw_sword_item()
  if not sword_item or sword_item.taken then
    return
  end
  local x = sword_item.x
  local y = sword_item.y + math.sin(clock * 3) * 2
  G:game_circle(x, y, 22 + math.sin(clock * 2) * 2, rgba(COL.gold, 0.14))
  G:game_line(x - 12, y + 12, x + 12, y - 12, '#ffe6a6', 4)
  G:game_line(x - 14, y + 2, x - 4, y + 12, '#c9942f', 3)
  G:game_line(x - 10, y + 16, x - 2, y + 8, '#c9942f', 3)
  G:game_text('SWORD', x, y + 28, 10, rgba(COL.gold, 0.95), 'center')
end

local function draw_key_item()
  if not key_item or key_item.taken then
    return
  end
  local x = key_item.x
  local y = key_item.y + math.sin(clock * 3.4) * 2
  G:game_circle(x, y, 19 + math.sin(clock * 2.2) * 2, rgba(COL.gold, 0.16))
  G:game_circle(x - 8, y - 2, 6, COL.gold)
  G:game_circle(x - 8, y - 2, 2.5, '#3a2a08')
  G:game_line(x - 2, y - 2, x + 14, y - 2, COL.gold, 4)
  G:game_line(x + 10, y - 2, x + 10, y + 7, COL.gold, 3)
  G:game_line(x + 14, y - 2, x + 14, y + 6, COL.gold, 3)
  G:game_text('KEY', x, y + 24, 10, rgba(COL.gold, 0.95), 'center')
end

local function draw_portal()
  local open = has_key
  local color = open and COL.gold or 'rgba(160,170,190,0.55)'
  local cx = portal.x + portal.w / 2
  if open then
    local pulse = 0.08 + 0.06 * math.sin(clock * 3)
    G:game_rect(portal.x - 10, portal.y - 10, portal.w + 20, portal.h + 20, rgba(COL.gold, pulse))
    G:game_line(cx, portal.y + 10, cx, portal.y + portal.h - 10, rgba(COL.gold, 0.22), 2)
  end
  G:game_rect(portal.x, portal.y, portal.w, portal.h, open and '#2b2416' or '#23262d')
  frame(portal.x, portal.y, portal.w, portal.h, color, 1)
  frame(portal.x - 4, portal.y - 4, portal.w + 8, portal.h + 8, color, 1)
  frame(portal.x + 4, portal.y + 4, portal.w - 8, portal.h - 8,
    open and rgba(COL.gold, 0.35) or 'rgba(160,170,190,0.20)', 1)
  G:game_text(open and 'GO' or 'LOCK', cx, portal.y + portal.h / 2, 11, color, 'center')
end

local function draw_checkpoint()
  if not checkpoint then
    return
  end
  local cp = checkpoint
  local base_y = cp.y + 34
  local c = checkpoint_active and COL.gold or 'rgba(160,170,190,0.55)'
  if checkpoint_active then
    G:game_circle(cp.x, base_y - 16, 26, rgba(COL.gold, 0.07))
    local wave = math.sin(clock * 6) * 2
    G:game_triangle(cp.x - 16, base_y - 28, cp.x - 16, base_y - 16, cp.x - 30, base_y - 22 + wave, COL.gold)
  end
  G:game_rect(cp.x - 16, base_y - 28, 3, 28, c)
  G:game_rect(cp.x + 13, base_y - 28, 3, 28, c)
  G:game_rect(cp.x - 22, base_y - 30, 44, 4, c)
  G:game_rect(cp.x - 13, base_y - 20, 26, 3, c)
  G:game_text('CP', cp.x, base_y - 44, 10, c, 'center')
end

local function draw_gems()
  for _, g in ipairs(gems) do
    if not g.taken then
      local bob = math.sin(clock * 3 + g.x * 0.02) * 3
      local y = g.y + bob
      local pulse = 0.10 + 0.05 * math.sin(clock * 2.4 + g.x)
      G:game_circle(g.x, y, 14, rgba(COL.gold, pulse))
      G:game_diamond(g.x, y, 7, COL.gold)
      G:game_diamond(g.x, y, 3.5, '#ffe6a6')
      G:game_line(g.x - 10, y, g.x - 6, y, 'rgba(255,230,166,0.55)', 1)
      G:game_line(g.x + 6, y, g.x + 10, y, 'rgba(255,230,166,0.55)', 1)
    end
  end
end

local function draw_hero()
  if invuln > 0 and math.floor(clock * 16) % 2 == 0 then
    return
  end
  local c = hero.form == 'fire' and COL.fire or COL.water
  local dark = hero.form == 'fire' and '#c94a3e' or '#3f86c4'
  local cx = hero.x + hero.w / 2
  local feet = hero.y + hero.h
  local air = not hero.on_ground
  local squash = hero.squash or 0
  local stretch = air and math.min(0.10, math.abs(hero.vy) / 9000) or 0
  local walk = (hero.on_ground and math.abs(hero.vx) > 20) and math.sin(clock * 16) or 0
  local w = hero.w * (1 + squash * 0.5 - stretch * 0.6)
  local h = hero.h * (1 - squash * 0.8 + stretch * 1.4)
  if hero.on_ground and math.abs(hero.vx) <= 20 then
    h = h * (1 + math.sin(clock * 2.2) * 0.02)
  end
  local bx = cx - w / 2
  local by = feet - h

  G:game_ellipse(cx, feet + 1, 15, 4, air and 'rgba(0,0,0,0.14)' or 'rgba(0,0,0,0.30)')
  G:game_circle(cx, by + h / 2, 24, rgba(c, 0.08))

  if hero.on_ground then
    local stride = walk * 3
    G:game_circle(cx - 7 + stride, feet - 2, 3.2, dark)
    G:game_circle(cx + 7 - stride, feet - 2, 3.2, dark)
  end

  G:game_roundrect(bx - 1, by - 1, w + 2, h + 2, 9, 'rgba(0,0,0,0.45)')
  G:game_roundrect(bx, by, w, h, 8, c)
  G:game_ellipse(cx - w * 0.18, by + h * 0.20, w * 0.22, h * 0.13, 'rgba(255,255,255,0.16)')

  local ex = cx + hero.facing * 2
  local ey = by + h * 0.36
  if (clock % 3.3) < 0.10 then
    G:game_line(ex - 6, ey, ex - 2, ey, 'rgba(255,255,255,0.92)', 1.5)
    G:game_line(ex + 2, ey, ex + 6, ey, 'rgba(255,255,255,0.92)', 1.5)
  else
    G:game_circle(ex - 4, ey, 2.6, '#ffffff')
    G:game_circle(ex + 4, ey, 2.6, '#ffffff')
    G:game_circle(ex - 4 + hero.facing * 0.8, ey, 1.2, '#1a1418')
    G:game_circle(ex + 4 + hero.facing * 0.8, ey, 1.2, '#1a1418')
  end
  G:game_line(ex - 2, ey + 8, ex + 2, ey + 8, 'rgba(90,30,40,0.55)', 1)

  local flame = math.sin(clock * 8) * 1.5
  if hero.form == 'fire' then
    G:game_circle(cx, by - 4 + flame, 5, '#ffb347')
    G:game_circle(cx, by - 8 + flame, 3, '#ffe08a')
  else
    G:game_circle(cx, by - 4 + flame, 5, '#8ed8ff')
    G:game_circle(cx, by - 8 + flame, 3, '#e6f7ff')
  end

  if has_sword then
    local sx = cx + hero.facing * (w / 2 + 2)
    local sy = by + h * 0.55
    G:game_line(sx, sy, sx + hero.facing * 18, sy - 12, '#ffe6a6', 3)
    G:game_line(sx, sy, sx + hero.facing * 5, sy - 1, '#c9942f', 2)
  end

  if attack_timer > 0 then
    local ax = cx
    local ay = by + h / 2
    G:game_line(ax, ay, ax + hero.facing * 52, ay - 14, 'rgba(255,230,166,0.32)', 2)
    G:game_line(ax, ay + 7, ax + hero.facing * 46, ay - 8, 'rgba(255,230,166,0.22)', 2)
    G:game_line(ax, ay, ax + hero.facing * 52, ay - 14, '#ffe6a6', 4)
    G:game_circle(ax + hero.facing * 52, ay - 14, 6, rgba(COL.gold, 0.5))
    G:game_diamond(ax + hero.facing * 52, ay - 14, 3, '#ffe6a6')
  end
end

local function draw_demon()
  if not demon then
    return
  end
  local bob = math.sin(clock * 4) * 3
  local x = demon.x
  local y = demon.y + bob
  local flap = math.sin(clock * 9) * 4
  local flashing = demon.flash and demon.flash > 0
  local body = flashing and '#c4506c' or '#7b2238'
  local wing = flashing and '#e07a92' or '#b43a5a'
  G:game_circle(x, y, 30 + math.sin(clock * 3) * 2, 'rgba(224,90,109,0.06)')
  G:game_circle(x, y, 26, 'rgba(224,90,109,0.12)')
  G:game_triangle(x - 12, y - 2, x - 29, y - 13 - flap, x - 16, y + 10, rgba(wing, 0.85))
  G:game_triangle(x + 12, y - 2, x + 29, y - 13 - flap, x + 16, y + 10, rgba(wing, 0.85))
  G:game_roundrect(x - 13, y - 11, 26, 28, 11, 'rgba(0,0,0,0.45)')
  G:game_roundrect(x - 12, y - 10, 24, 26, 10, body)
  G:game_ellipse(x - 4, y - 5, 5, 3, 'rgba(255,255,255,0.10)')
  G:game_triangle(x - 11, y - 9, x - 5, y - 23, x, y - 10, '#e05a6d')
  G:game_triangle(x + 11, y - 9, x + 5, y - 23, x, y - 10, '#e05a6d')
  G:game_circle(x - 5, y - 2, 2.6, '#ffe08a')
  G:game_circle(x + 5, y - 2, 2.6, '#ffe08a')
  G:game_circle(x - 5, y - 2, 1.1, '#1a0b10')
  G:game_circle(x + 5, y - 2, 1.1, '#1a0b10')
  G:game_line(x - 5, y + 8, x + 5, y + 8, '#ffb3c1', 2)
  for i = 1, demon.max_hp do
    local hx = x - (demon.max_hp - i) * 14
    draw_heart(hx, y - 38, 5, i <= demon.hp and '#ff5a6e' or 'rgba(255,255,255,0.16)')
  end
  G:game_text('小恶魔', x, y + 30, 10, 'rgba(255,179,193,0.75)', 'center')
end

local function draw_hud()
  -- translucent top bar, like the blog header
  G:game_rect(0, 0, W, 88, 'rgba(17,19,23,0.72)')
  G:game_line(0, 88, W, 88, 'rgba(255,78,78,0.22)', 1)

  G:game_text(string.format('%02d / 08', level_index), 24, 24, 12, COL.muted, 'left')
  G:game_text(level.key .. ' · ' .. level.name, 24, 50, 22, level.accent, 'left')

  for i = 1, max_hp do
    draw_heart_outlined(W - 24 - (max_hp - i) * 20, 24, 7, i <= hp and '#ff5a6e' or 'rgba(255,255,255,0.14)')
  end

  local form_name = hero.form == 'fire' and '火形态' or '水形态'
  local form_color = hero.form == 'fire' and COL.fire or COL.water
  G:game_circle(W - 30, 48, 4, form_color)
  G:game_text(form_name, W - 40, 48, 13, form_color, 'right')
  G:game_text(
    (has_sword and '剑 ✓' or '剑 ✗') .. '  ·  ' .. (has_key and 'KEY ✓' or 'KEY ✗') ..
    '  ·  宝石 ' .. score .. '  ·  死亡 ' .. deaths .. '  ·  ' .. string.format('%.1f', run_time) .. 's',
    W - 24, 70, 11, COL.muted, 'right'
  )

  local objective
  if not has_sword then
    objective = '寻找宝剑'
  elseif demon then
    objective = '击败小恶魔'
  elseif not has_key then
    objective = '拾取 KEY'
  else
    objective = '进入传送门'
  end
  G:game_text('目标 · ' .. objective, W / 2, 70, 12, '#b9b1b1', 'center')

  if demon then
    G:game_text('小恶魔 ' .. demon.hp .. ' / ' .. demon.max_hp, W / 2, 26, 12, '#ff8a9a', 'center')
  elseif not has_key then
    G:game_text('小恶魔已击败 · 拾取 KEY', W / 2, 26, 12, COL.gold, 'center')
  end

  -- progress line across the whole level
  local prog = math.max(0, math.min(1, (hero.x + hero.w) / math.max(1, level.world_w)))
  G:game_line(0, 87, W, 87, 'rgba(255,255,255,0.05)', 1)
  G:game_line(0, 87, prog * W, 87, 'rgba(255,78,78,0.75)', 2)
  G:game_diamond(prog * W, 87, 3, '#ff7c7c')
end

local function draw_game()
  if not level then
    return
  end
  local sx, sy = 0, 0
  if shake > 0 then
    sx = (math.random() - 0.5) * shake
    sy = (math.random() - 0.5) * shake
  end
  G:game_camera(0)
  draw_bg()
  G:game_camera(cam_x + sx, sy)
  draw_decor()
  draw_checkpoint()
  draw_rails()
  draw_platforms()
  draw_hazards()
  draw_rise()
  draw_sword_item()
  draw_key_item()
  draw_gems()
  draw_portal()
  draw_hero()
  draw_demon()
  draw_particles()
  draw_popups()
  G:game_camera(0)
  draw_hud()
  if hurt_flash > 0 then
    local a = math.min(0.32, hurt_flash * 0.9)
    local red = string.format('rgba(255,48,64,%.2f)', a)
    G:game_rect(0, 0, W, 9, red)
    G:game_rect(0, H - 9, W, 9, red)
    G:game_rect(0, 0, 9, H, red)
    G:game_rect(W - 9, 0, 9, H, red)
  end
end

local function draw_panel(w, h)
  local x = W / 2 - w / 2
  local y = H / 2 - h / 2
  G:game_rect(x + 3, y + 7, w, h, 'rgba(0,0,0,0.35)')
  G:game_rect(x, y, w, h, '#272b30')
  frame(x + 2, y + 2, w - 4, h - 4, COL.border, 2)
  frame(x - 5, y - 5, w + 10, h + 10, COL.border, 2)
end

local function draw_fade()
  if fade_in > 0 then
    G:game_rect(0, 0, W, H, string.format('rgba(8,9,12,%.2f)', math.min(0.7, fade_in * 1.15)))
  end
end

local function draw_intro()
  G:game_rect(0, 0, W, H, 'rgba(16,18,22,0.78)')
  draw_panel(660, 210)
  G:game_text(level.key, W / 2, H / 2 - 44, 54, level.accent, 'center')
  G:game_text(level.name, W / 2, H / 2 + 8, 24, COL.text, 'center')
  G:game_text(level.hint, W / 2, H / 2 + 48, 14, COL.muted, 'center')
  draw_fade()
end

local function draw_clear()
  G:game_rect(0, 0, W, H, 'rgba(16,18,22,0.80)')
  draw_panel(540, 190)
  G:game_text(level.key, W / 2, H / 2 - 38, 54, level.accent, 'center')
  G:game_text(level.name .. ' CLEAR', W / 2, H / 2 + 20, 24, COL.text, 'center')
  G:game_text('宝石 ' .. score .. '  ·  用时 ' .. string.format('%.1f', run_time) .. 's',
    W / 2, H / 2 + 54, 13, COL.muted, 'center')
  draw_fade()
end

local function draw_pause()
  G:game_rect(0, 0, W, H, 'rgba(16,18,22,0.78)')
  draw_panel(420, 180)
  G:game_text('PAUSED', W / 2, H / 2 - 18, 40, '#ff5252', 'center')
  G:game_text('按 P 继续', W / 2, H / 2 + 38, 16, COL.muted, 'center')
  draw_fade()
end

local function draw_title()
  G:game_camera(0)
  G:game_bg('#242830', '#1b1f24')
  soft_disc(150, 470, 130, '#ff5252', 0.012)
  soft_disc(820, 130, 100, '#ff5252', 0.010)
  draw_stars()
  G:game_text('CTF 勇者试炼', W / 2, 64, 42, '#ff5252', 'center')
  G:game_text('选择关卡', W / 2, 108, 18, COL.muted, 'center')
  G:game_line(W / 2 - 40, 128, W / 2 + 40, 128, 'rgba(255,78,78,0.65)', 2)

  local card_w, card_h = 190, 108
  local gap_x, gap_y = 18, 16
  local start_x = (W - (4 * card_w + 3 * gap_x)) / 2
  local start_y = 140

  for i, lvl in ipairs(LEVELS) do
    local col = (i - 1) % 4
    local row = math.floor((i - 1) / 4)
    local x = start_x + col * (card_w + gap_x)
    local y = start_y + row * (card_h + gap_y)
    local selected = i == selected_level

    if selected then
      -- active state, like the blog's filled sidebar button
      G:game_rect(x, y, card_w, card_h, '#ff5252')
      frame(x, y, card_w, card_h, '#272b30', 2)
      frame(x - 5, y - 5, card_w + 10, card_h + 10, '#272b30', 2)
      G:game_text(tostring(i), x + 16, y + 22, 16, '#ffecec', 'left')
      G:game_text(lvl.key, x + 16, y + 52, 22, '#ffffff', 'left')
      G:game_text(lvl.name, x + 16, y + 80, 14, '#ffecec', 'left')
      G:game_text('▶', x + card_w - 22, y + 22, 16, '#ffffff', 'center')
      for d = 1, 3 do
        local on = d <= math.ceil(i / 3)
        G:game_circle(x + card_w - 34 + (d - 1) * 10, y + 96, 2.5,
          on and '#ffffff' or 'rgba(255,255,255,0.22)')
      end
    else
      G:game_rect(x, y, card_w, card_h, '#272b30')
      frame(x + 2, y + 2, card_w - 4, card_h - 4, COL.border, 2)
      frame(x - 5, y - 5, card_w + 10, card_h + 10, COL.border, 2)
      G:game_text(tostring(i), x + 16, y + 22, 16, COL.muted, 'left')
      G:game_text(lvl.key, x + 16, y + 52, 22, lvl.accent, 'left')
      G:game_text(lvl.name, x + 16, y + 80, 14, COL.text, 'left')
      for d = 1, 3 do
        local on = d <= math.ceil(i / 3)
        G:game_circle(x + card_w - 34 + (d - 1) * 10, y + 96, 2.5,
          on and lvl.accent or 'rgba(255,255,255,0.12)')
      end
    end
  end

  G:game_text('左 / 右 选择　　Enter / 空格 开始　　数字 1–8 直选', W / 2, 500, 15, COL.text, 'center')
  G:game_text('3 点生命 · 找宝剑 · 打小恶魔 · 拿 KEY · 开门', W / 2, 532, 13, COL.muted, 'center')
  G:game_text('▶  按 Enter 开始', W / 2, 566, 14,
    string.format('rgba(255,124,124,%.2f)', 0.45 + 0.35 * (0.5 + 0.5 * math.sin(clock * 3))), 'center')
  draw_fade()
end

local function draw_win()
  G:game_camera(0)
  G:game_bg('#242830', '#1b1f24')
  soft_disc(160, 420, 140, '#ff5252', 0.014)
  soft_disc(800, 160, 110, '#ff5252', 0.012)
  draw_stars()
  G:game_text('八关全通', W / 2, 150, 50, '#ff5252', 'center')
  G:game_text('CTF 勇者', W / 2, 205, 24, COL.text, 'center')
  G:game_text('死亡 ' .. deaths .. '   宝石 ' .. score .. '   用时 ' .. string.format('%.1f', run_time) .. 's', W / 2, 290, 18, COL.muted, 'center')
  G:game_text('按 Enter / 空格 返回选关', W / 2, 380, 20, '#ff8a9a', 'center')
  draw_fade()
end

update_hero = function(dt)
  local left = G:game_input('left')
  local right = G:game_input('right')
  local jump = G:game_input('jump')

  if invuln > 0 then
    invuln = invuln - dt
  end
  if hero.squash and hero.squash > 0 then
    hero.squash = math.max(0, hero.squash - dt)
  end
  if attack_cooldown > 0 then
    attack_cooldown = attack_cooldown - dt
  end
  if attack_timer > 0 then
    attack_timer = attack_timer - dt
  end

  if pressed('attack') and has_sword and attack_cooldown <= 0 then
    attack_timer = 0.18
    attack_cooldown = 0.4
    if demon then
      local cx = hero.x + hero.w / 2
      local cy = hero.y + hero.h / 2
      local dx = demon.x - cx
      local dy = demon.y - cy
      if math.abs(dx) < 62 and math.abs(dy) < 72 and dx * hero.facing > -12 then
        demon.hp = demon.hp - 1
        demon.flash = 0.12
        burst(demon.x, demon.y, '#ff8a9a', 16)
        if demon.hp <= 0 then
          key_item = {x = demon.x, y = demon.y, taken = false}
          burst(demon.x, demon.y, COL.gold, 30)
          demon = nil
        else
          demon.x = demon.x + (dx > 0 and 60 or -60)
          demon.y = demon.y - 40
        end
      end
    end
  end

  if pressed('switch') then
    hero.form = hero.form == 'fire' and 'water' or 'fire'
    burst(hero.x + hero.w / 2, hero.y + hero.h / 2, hero.form == 'fire' and COL.fire or COL.water, 10)
  end

  local dir = (right and 1 or 0) - (left and 1 or 0)
  if dir ~= 0 then
    hero.vx = hero.vx + dir * ACCEL * dt
    if hero.vx > MOVE then
      hero.vx = MOVE
    elseif hero.vx < -MOVE then
      hero.vx = -MOVE
    end
    hero.facing = dir
  else
    local friction = ACCEL * dt
    if math.abs(hero.vx) <= friction then
      hero.vx = 0
    else
      hero.vx = hero.vx - (hero.vx > 0 and friction or -friction)
    end
  end

  if jump and not hero.jump_held and hero.on_ground then
    hero.vy = JUMP
    hero.on_ground = false
  end
  hero.jump_held = jump

  hero.vy = hero.vy + GRAVITY * dt
  if hero.vy > 1300 then
    hero.vy = 1300
  end

  local was_ground = hero.on_ground
  move_hero(dt)
  if not was_ground and hero.on_ground then
    hero.squash = 0.14
    dust(hero.x + hero.w / 2, hero.y + hero.h, 5)
  end
  if hero.on_ground and math.abs(hero.vx) > 200 and math.random() < dt * 5 then
    dust(hero.x + hero.w / 2, hero.y + hero.h, 1)
  end
end

function game_step(dt)
  dt = math.min(dt or 0.016, 0.033)
  clock = clock + dt
  if fade_in > 0 then
    fade_in = math.max(0, fade_in - dt * 1.4)
  end

  local start_p = pressed('start')
  local restart_p = pressed('restart')
  local pause_p = pressed('pause')
  local next_p = pressed('next')
  local menu_p = pressed('menu')

  if mode == 'title' then
    if pressed('left') then
      selected_level = selected_level - 1
      if selected_level < 1 then
        selected_level = #LEVELS
      end
    end
    if pressed('right') then
      selected_level = selected_level + 1
      if selected_level > #LEVELS then
        selected_level = 1
      end
    end
    for i = 1, #LEVELS do
      if pressed('level' .. i) then
        selected_level = i
      end
    end
    draw_title()
    if start_p then
      start_game()
    end
    return
  end

  if mode == 'win' then
    draw_win()
    if restart_p or start_p then
      mode = 'title'
      fade_in = 0.4
    end
    return
  end

  if menu_p then
    mode = 'title'
    fade_in = 0.4
    return
  end

  if pause_p then
    if mode == 'pause' then
      mode = 'play'
    else
      mode = 'pause'
    end
  end

  if mode == 'pause' then
    draw_game()
    draw_pause()
    return
  end

  if restart_p then
    load_level(level_index)
    return
  end

  if mode == 'clear' then
    clear_timer = clear_timer - dt
    draw_game()
    draw_clear()
    if clear_timer <= 0 then
      if level_index >= #LEVELS then
        mode = 'win'
      else
        load_level(level_index + 1)
      end
    end
    return
  end

  if next_p then
    if level_index >= #LEVELS then
      mode = 'win'
    else
      load_level(level_index + 1)
    end
    return
  end

  if intro_timer > 0 then
    intro_timer = intro_timer - dt
    draw_game()
    draw_intro()
    return
  end

  update(dt)
  draw_game()
end
