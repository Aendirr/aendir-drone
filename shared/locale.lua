local function withFallback(target, fallback)
    for key, value in pairs(fallback) do
        if target[key] == nil then
            target[key] = value
        elseif type(value) == 'table' and type(target[key]) == 'table' then
            withFallback(target[key], value)
        end
    end
    return target
end

Config.Text = withFallback(Locales[Config.Locale] or {}, Locales.en)
