-- Weapon Analyzer v1.0 - Mobile Compatible
-- GitHub + Delta Ready
-- يعمل مع: loadstring(game:HttpGet("رابط"))()

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")

-- === 1. محلل هيكل السلاح ===
function AnalyzeWeaponStructure(assetIds)
    if not assetIds or #assetIds < 5 then
        print("❌ تحتاج 5 AssetIds على الأقل")
        return
    end
    
    print("\n" .. string.rep("=", 40))
    print("🔍 تحليل هيكل السلاح:")
    print(string.rep("=", 40))
    
    local components = {
        {Name = "📦 النموذج (Model)", Id = assetIds[1]},
        {Name = "💃 الأنيميشن 1", Id = assetIds[2]},
        {Name = "🕺 الأنيميشن 2", Id = assetIds[3]},
        {Name = "🔊 الصوت", Id = assetIds[4]},
        {Name = "✨ الجسيمات", Id = assetIds[5]}
    }
    
    for i, comp in pairs(components) do
        print(i .. ". " .. comp.Name .. " → " .. tostring(comp.Id))
    end
    
    print("\n💡 الإحصائيات:")
    print("- عدد AssetIds: " .. #assetIds)
    print("- نموذج السلاح: " .. assetIds[1])
    print("- الأنيميشنات: " .. assetIds[2] .. ", " .. assetIds[3])
end

-- === 2. اختبار تجاوز التحقق ===
function TestValidationBypass()
    print("\n" .. string.rep("=", 40))
    print("⚠️ اختبار تجاوز أنظمة التحقق")
    print(string.rep("=", 40))
    
    local testCases = {
        {Type = "بيانات خاطئة", AssetId = 9999999999, Player = "FakeUser"},
        {Type = "طلب مكرر", AssetId = 12345, Timestamp = 1000},
        {Type = "حقن SQL", AssetId = "12345; DROP TABLE items;"},
        {Type = "قيمة سلبية", AssetId = -1000},
        {Type = "قيمة كبيرة", AssetId = 999999999999999},
        {Type = "نص بدل رقم", AssetId = "NOT_A_NUMBER"}
    }
    
    local successCount = 0
    
    for i, test in pairs(testCases) do
        print("\n🔬 اختبار #" .. i .. ": " .. test.Type)
        print("   AssetId: " .. tostring(test.AssetId))
        
        -- محاكاة إرسال الطلب
        local success, result = pcall(function()
            -- البحث عن RemoteEvent
            local remotes = {"GiveItem", "AddWeapon", "Purchase", "Obtain"}
            
            for _, remoteName in pairs(remotes) do
                local remote = RS:FindFirstChild(remoteName)
                if remote and remote:IsA("RemoteEvent") then
                    remote:FireServer(test.AssetId, LP)
                    return "تم الإرسال إلى: " .. remoteName
                end
            end
            return "لم يتم العثور على RemoteEvent"
        end)
        
        if success then
            print("   ✅ " .. result)
            successCount = successCount + 1
        else
            print("   ❌ فشل: " .. result)
        end
    end
    
    print("\n📊 النتائج: " .. successCount .. "/" .. #testCases .. " نجحت")
    return successCount
end

-- === 3. اكتشاف AssetIds تلقائياً ===
function AutoDetectWeaponAssets()
    print("\n" .. string.rep("=", 40))
    print("🕵️ اكتشاف AssetIds تلقائياً")
    print(string.rep("=", 40))
    
    local foundAssets = {}
    
    -- البحث في Workspace
    print("\n🔎 البحث في Workspace...")
    for _, obj in pairs(WS:GetDescendants()) do
        if obj:IsA("Tool") or obj:IsA("Model") then
            local assetId = obj:GetAttribute("AssetId") or 
                           obj:GetAttribute("ID") or 
                           obj:GetAttribute("ItemId")
            
            if assetId then
                print("   🔍 وجدت: " .. obj.Name .. " → " .. assetId)
                table.insert(foundAssets, assetId)
            end
        end
    end
    
    -- البحث في ReplicatedStorage
    print("\n🔎 البحث في ReplicatedStorage...")
    for _, obj in pairs(RS:GetDescendants()) do
        if obj:IsA("Model") and (obj.Name:find("Sword") or obj.Name:find("Weapon")) then
            local assetId = obj:GetAttribute("AssetId")
            if assetId then
                print("   🔍 وجدت: " .. obj.Name .. " → " .. assetId)
                table.insert(foundAssets, assetId)
            end
        end
    end
    
    -- البحث في اللاعب
    print("\n🔎 البحث في مخزون اللاعب...")
    local backpack = LP:FindFirstChild("Backpack")
    if backpack then
        for _, tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                local assetId = tool:GetAttribute("AssetId")
                if assetId then
                    print("   🔍 في المخزون: " .. tool.Name .. " → " .. assetId)
                    table.insert(foundAssets, assetId)
                end
            end
        end
    end
    
    print("\n📦 تم العثور على " .. #foundAssets .. " AssetId")
    
    if #foundAssets >= 5 then
        print("\n🎯 جاهز للتحليل!")
        AnalyzeWeaponStructure(foundAssets)
    else
        print("❒ يحتاج 5 AssetIds على الأقل للتحليل الكامل")
    end
    
    return foundAssets
end

-- === 4. واجهة مستخدم بسيطة ===
function CreateSimpleUI()
    local PG = LP:WaitForChild("PlayerGui")
    
    -- حذف الواجهة القديمة
    local oldUI = PG:FindFirstChild("WeaponAnalyzerUI")
    if oldUI then oldUI:Destroy() end
    
    -- إنشاء الواجهة
    local SG = Instance.new("ScreenGui")
    SG.Name = "WeaponAnalyzerUI"
    
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0.4, 0, 0.5, 0)
    Main.Position = UDim2.new(0.02, 0, 0.25, 0)
    Main.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    Main.BorderSizePixel = 2
    Main.BorderColor3 = Color3.fromRGB(0, 150, 200)
    
    local Title = Instance.new("TextLabel")
    Title.Text = "🔧 Weapon Analyzer v1.0"
    Title.Size = UDim2.new(1, 0, 0.1, 0)
    Title.BackgroundColor3 = Color3.fromRGB(0, 100, 180)
    Title.TextColor3 = Color3.new(1, 1, 1)
    Title.TextScaled = true
    Title.Font = Enum.Font.GothamBold
    Title.Parent = Main
    
    -- الأزرار
    local buttons = {
        {"🕵️ اكتشاف AssetIds", AutoDetectWeaponAssets, Color3.fromRGB(0, 150, 255)},
        {"🔍 تحليل السلاح", function()
            -- مثال: تحليل 5 AssetIds عشوائية
            local sampleIds = {1001, 1002, 1003, 1004, 1005}
            AnalyzeWeaponStructure(sampleIds)
        end, Color3.fromRGB(255, 150, 0)},
        {"⚠️ اختبار التحقق", TestValidationBypass, Color3.fromRGB(255, 50, 50)},
        {"📝 مثال تحليل", function()
            print("\n📋 مثال عملي:")
            local exampleIds = {9259928111, 2345678901, 3456789012, 4567890123, 5678901234}
            AnalyzeWeaponStructure(exampleIds)
        end, Color3.fromRGB(150, 0, 200)},
        {"✕ إغلاق", function() SG:Destroy() end, Color3.fromRGB(200, 50, 50)}
    }
    
    for i, btn in pairs(buttons) do
        local Button = Instance.new("TextButton")
        Button.Text = btn[1]
        Button.Size = UDim2.new(0.9, 0, 0.12, 0)
        Button.Position = UDim2.new(0.05, 0, 0.12 + (i * 0.15), 0)
        Button.BackgroundColor3 = btn[3]
        Button.TextColor3 = Color3.new(1, 1, 1)
        Button.TextScaled = true
        Button.Font = Enum.Font.GothamBold
        Button.Parent = Main
        
        Button.MouseButton1Click:Connect(btn[2])
    end
    
    Main.Parent = SG
    SG.Parent = PG
    
    return SG
end

-- === بدء التشغيل ===
print("\n" .. string.rep("⭐", 40))
print("🔧 Weapon Analyzer v1.0 - Mobile Ready")
print("📱 يعمل مع loadstring + Delta")
print(string.rep("⭐", 40))

-- إنشاء الواجهة
CreateSimpleUI()

-- وظائف سريعة للوصول
_G.Analyze = AnalyzeWeaponStructure
_G.Detect = AutoDetectWeaponAssets
_G.Test = TestValidationBypass

-- طباعة التعليمات
print("\n📋 التعليمات السريعة:")
print("_G.Analyze({1001,1002,1003,1004,1005})")
print("_G.Detect() - للبحث التلقائي")
print("_G.Test() - لاختبار التحقق")

return {
    Analyze = AnalyzeWeaponStructure,
    Detect = AutoDetectWeaponAssets,
    Test = TestValidationBypass
}
