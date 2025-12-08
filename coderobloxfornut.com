<!DOCTYPE html>
<html lang="th">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🛠️ World Trigger Game Logic (Luau Code Collection)</title>
    <style>
        /* สไตล์ CSS สำหรับจัดหน้าเว็บและกล่องโค้ด */
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f0f2f5; color: #333; margin: 0; padding: 20px; }
        .container { max-width: 900px; margin: 0 auto; background: white; padding: 30px; border-radius: 12px; box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1); }
        h1 { color: #d9534f; /* สีแดงสำหรับหัวข้อ */ text-align: center; margin-bottom: 30px; }
        .code-section { margin-bottom: 40px; padding: 20px; border: 1px solid #ddd; border-radius: 8px; background-color: #ffffff; }
        .code-section h2 { color: #007bff; margin-top: 0; border-bottom: 2px solid #007bff; padding-bottom: 5px; }
        .code-box { background-color: #272822; /* พื้นหลังสีดำสำหรับโค้ด */ color: #f8f8f2; padding: 15px; border-radius: 6px; margin-top: 10px; overflow-x: auto; position: relative; }
        .code-box pre { margin: 0; white-space: pre-wrap; word-break: break-all; font-family: Consolas, monospace; font-size: 14px; }
        .description { margin-top: 10px; color: #555; font-style: italic; }
        .copy-btn { position: absolute; top: 10px; right: 10px; background-color: #28a745; /* สีเขียวสำหรับปุ่มคัดลอก */ color: white; border: none; padding: 5px 10px; border-radius: 4px; cursor: pointer; font-size: 12px; transition: background-color 0.3s; }
        .copy-btn:hover { background-color: #1e7e34; }
    </style>
</head>
<body>

    <div class="container">
        <h1>🛠️ โค้ดจำลอง Luau สำหรับเกม World Trigger </h1>
        <p style="text-align: center;">กดปุ่ม "คัดลอก" ใต้แต่ละส่วน แล้วนำไปวางใน Script ที่เหมาะสมใน Roblox Studio</p>

        <div class="code-section">
            <h2>1. 📈 ระบบเลเวลพื้นฐาน (Farming & Leveling)</h2>
            <p class="description">
                **หน้าที่:** สคริปต์นี้จัดการการเพิ่มค่าประสบการณ์ (XP) และการอัพเลเวลของผู้เล่น โค้ดนี้ควรวางใน **ServerScriptService**
            </p>
            <div class="code-box">
                <pre id="code1">
-- [[ Scripting: Luau (Roblox) ]]
local Players = game:GetService("Players")

local function GiveXP(player, amount)
    local stats = player:FindFirstChild("PlayerStats")
    if stats and stats:FindFirstChild("Level") and stats:FindFirstChild("XP") then
        stats.XP.Value = stats.XP.Value + amount
        
        local requiredXP = stats.Level.Value * 100 -- สูตรคำนวณ XP ที่ต้องการ
        while stats.XP.Value >= requiredXP do
            stats.Level.Value = stats.Level.Value + 1
            stats.XP.Value = stats.XP.Value - requiredXP
            requiredXP = stats.Level.Value * 100 
            -- **TODO:** เพิ่มโค้ดสำหรับเพิ่มสเตตัส (เช่น Health, Trion Capacity)
        end
    end
end
-- **ตัวอย่างการเรียกใช้:** GiveXP(playerInstance, 50)
                </pre>
                <button class="copy-btn" onclick="copyCode('code1')">คัดลอก</button>
            </div>
        </div>

        <div class="code-section">
            <h2>2. ⚡ ระบบพลังงาน Trion (Consume & Recharge)</h2>
            <p class="description">
                **หน้าที่:** จัดการการใช้พลังงาน (Trion/Mana) เมื่อใช้ความสามารถ และการฟื้นฟูพลังงานอัตโนมัติ โค้ดนี้ควรวางใน **ServerScript**
            </p>
            <div class="code-box">
                <pre id="code2">
-- ฟังก์ชันสำหรับใช้พลังงาน
local function ConsumeEnergy(player, cost)
    local energy = player.PlayerStats.Energy.Value
    if energy >= cost then
        player.PlayerStats.Energy.Value = energy - cost
        return true -- ใช้พลังงานสำเร็จ
    else
        return false -- พลังงานไม่พอ
    end
end

-- ฟังก์ชันสำหรับฟื้นฟูพลังงาน (Recharge)
local function RechargeEnergy(player)
    local stats = player.PlayerStats
    local maxEnergy = stats.Level.Value * 20 
    stats.Energy.Value = math.min(stats.Energy.Value + 1, maxEnergy) 
end

-- **TODO:** สร้าง Loop ให้ฟังก์ชัน RechargeEnergy ทำงานทุก 1 วินาที
                </pre>
                <button class="copy-btn" onclick="copyCode('code2')">คัดลอก</button>
            </div>
        </div>

        <div class="code-section">
            <h2>3. ⚔️ ระบบจัดอันดับ (Ranked PvP Rating)</h2>
            <p class="description">
                **หน้าที่:** คำนวณและปรับแต้มแรงค์ (Rating) ของผู้เล่นหลังการต่อสู้ PvP (คล้ายระบบ ELO) โค้ดนี้ควรวางใน **ServerScript**
            </p>
            <div class="code-box">
                <pre id="code3">
-- ฟังก์ชันปรับแต้มแรงค์
local function AdjustRankRating(winner, loser)
    local K_FACTOR = 32 -- ปัจจัยในการปรับแต้ม
    local winnerStats = winner.PlayerStats
    local loserStats = loser.PlayerStats

    local winnerRating = winnerStats.RankRating.Value
    local loserRating = loserStats.RankRating.Value

    -- คำนวณความน่าจะเป็นที่ผู้ชนะจะชนะ (Expected Score)
    local expectedWinner = 1 / (1 + math.pow(10, (loserRating - winnerRating) / 400))
    
    -- คำนวณแต้มที่เปลี่ยนแปลง
    local ratingChangeWinner = math.ceil(K_FACTOR * (1 - expectedWinner))
    local ratingChangeLoser = math.floor(K_FACTOR * (0 - (1 - expectedWinner)))

    -- ปรับแต้ม
    winnerStats.RankRating.Value = winnerRating + ratingChangeWinner
    loserStats.RankRating.Value = loserRating + ratingChangeLoser
end
-- **ตัวอย่างการเรียกใช้:** AdjustRankRating(playerA, playerB)
                </pre>
                <button class="copy-btn" onclick="copyCode('code3')">คัดลอก</button>
            </div>
        </div>
        
        <div class="code-section">
            <h2>4. 🎨 การจัดการสี Trigger (Normal & Black)</h2>
            <p class="description">
                **หน้าที่:** จัดเก็บข้อมูลสีและเอฟเฟกต์สำหรับ Trigger ปกติ (ฟ้ามิ้นท์) และ Black Trigger (ดำแดง) โค้ดนี้ควรวางใน **ModuleScript** และต้อง `require` ไปใช้ใน Script อื่น
            </p>
            <div class="code-box">
                <pre id="code4">
-- [[ ModuleScript: TriggerConfig ]]
local TriggerConfig = {}

TriggerConfig.Colors = {
    -- สีสำหรับ Trigger ปกติ (Normal Trigger - ฟ้ามิ้นท์)
    Normal = {
        Color3 = Color3.fromRGB(152, 255, 240), 
        NeonIntensity = 1.2,
        TrailTexture = "rbxassetid://..." -- ต้องใส่รหัสเท็กซ์เจอร์จริง
    },
    
    -- สีสำหรับ Black Trigger (ดำแดง)
    Black = {
        Color3 = Color3.fromRGB(200, 10, 10), 
        NeonIntensity = 2.0,
        TrailTexture = "rbxassetid://..." -- ต้องใส่รหัสเท็กซ์เจอร์จริง
    }
}

return TriggerConfig
                </pre>
                <button class="copy-btn" onclick="copyCode('code4')">คัดลอก</button>
            </div>
        </div>

    </div>

    <script>
        function copyCode(elementId) {
            var codeToCopy = document.getElementById(elementId).innerText;
            navigator.clipboard.writeText(codeToCopy).then(function() {
                // เปลี่ยนข้อความปุ่มเป็น "คัดลอกแล้ว!" ชั่วคราว
                var button = event.target;
                var originalText = button.innerText;
                button.innerText = "คัดลอกแล้ว!";
                setTimeout(function() {
                    button.innerText = originalText;
                }, 1000);
            }, function(err) {
                console.error('ไม่สามารถคัดลอกได้: ', err);
                alert("ไม่สามารถคัดลอกได้: กรุณาเลือกข้อความด้วยมือแล้วคัดลอก");
            });
        }
    </script>

</body>
</html>
