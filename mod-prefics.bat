@echo off
title Offline Java 8 Mod Builder (Minecraft 1.21.4)

echo Checking your Java 8 compiler...
javac -version
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: You only have JRE 8, not JDK 8! Install JDK 8 or add javac to PATH.
    pause
    exit /b 1
)

echo Creating mod source code...
mkdir "src\com\example" 2>nul
mkdir "out" 2>nul

(
echo {
echo   "schemaVersion": 1,
echo   "id": "prefixmod",
echo   "version": "1.0.0",
echo   "name": "Prefix Mod",
echo   "environment": "*",
echo   "entrypoints": { "main": [ "com.example.PrefixMod" ] },
echo   "depends": { "fabricloader": ">=0.16.0", "minecraft": "~1.21.4" }
echo }
) > "out\fabric.mod.json"

(
echo package com.example;
echo import com.mojang.brigadier.arguments.StringArgumentType;
echo import net.fabricmc.api.ModInitializer;
echo import net.fabricmc.fabric.api.command.v2.CommandRegistrationCallback;
echo import net.fabricmc.fabric.api.message.v1.ServerMessageEvents;
echo import net.minecraft.commands.Commands;
echo import net.minecraft.commands.arguments.EntityArgument;
echo import net.minecraft.network.chat.Component;
echo import net.minecraft.network.chat.MutableComponent;
echo import net.minecraft.server.level.ServerPlayer;
echo import java.util.HashMap;
echo import java.util.Map;
echo import java.util.UUID;
echo public class PrefixMod implements ModInitializer {
echo     private static final Map^<UUID, String^> PLAYER_RANKS = new HashMap^<^>^(^);
echo     @Override
echo     public void onInitialize^(^) {
echo         CommandRegistrationCallback.EVENT.register^(^(dispatcher, registryAccess, environment^) -^> {
echo             dispatcher.register^(Commands.literal^("setprefix"^)
echo                 .requires^(source -^> source.hasPermission^(2^)^)
echo                 .then^(Commands.argument^("target", EntityArgument.player^(^)^)
echo                 .then^(Commands.argument^("rank", StringArgumentType.word^(^)^)
echo                     .suggests^(^(context, builder^) -^> {
echo                         builder.suggest^("player"^); builder.suggest^("vip"^); builder.suggest^("master"^); builder.suggest^("dragon"^); builder.suggest^("admin"^);
echo                         return builder.buildFuture^(^);
echo                     }^)
echo                     .executes^(context -^> {
echo                         ServerPlayer target = EntityArgument.getPlayer^(context, "target"^);
echo                         String rank = StringArgumentType.getString^(context, "rank"^).toLowerCase^(^);
echo                         PLAYER_RANKS.put^(target.getUUID^(^), rank^);
echo                         context.getSource^(^).sendSuccess^(^(^) -^> Component.literal^("\u00A7aPrefix updated for " + target.getName^(^).getString^(^)^), true^);
echo                         return 1;
echo                     }^)^)^)^);
echo         }^);
echo         ServerMessageEvents.ALLOW_CHAT_MESSAGE.register^(^(message, sender, params^) -^> {
echo             String rank = PLAYER_RANKS.getOrDefault^(sender.getUUID^(^), "player"^);
echo             MutableComponent fullMessage = Component.empty^(^)
echo                 .append^(getPrefixComponent^(rank^)^)
echo                 .append^(Component.literal^(" \u00A7f" + sender.getName^(^).getString^(^) + "\u00A77: \u00A7f"^)^)
echo                 .append^(message.decoratedContent^(^)^);
echo             sender.server.getPlayerList^(^).broadcastSystemMessage^(fullMessage, false^);
echo             return false;
echo         }^);
echo     }
echo     private MutableComponent getPrefixComponent^(String rank^) {
echo         if ^("vip".equals^(rank^)^) return Component.literal^("\u00A7a[\u0412\u0418\u041F]"^);
echo         if ^("master".equals^(rank^)^) return Component.literal^("\u00A79[\u041C\u0430\u0441\u0442\u0435\u0440]"^);
echo         if ^("dragon".equals^(rank^)^) return Component.literal^("\u00A75[\u0414\u0440\u0430\u043A\u043E\u043D]"^);
echo         if ^("admin".equals^(rank^)^) return Component.literal^("\u00A7c[\u0410\u0434\u043C\u0438\u043D]"^);
echo         return Component.literal^("\u00A77[\u0418\u0433\u0440\u043E\u043A]"^);
echo     }
echo }
) > "src\com\example\PrefixMod.java"

echo Compiling with your Java 8...
javac -cp ".;*" -d out "src\com\example\PrefixMod.java"

if %ERRORLEVEL% NEQ 0 (
    echo COMPILE ERROR! Make sure 1.21.4.jar, fabric-api.jar and fabric-loader.jar are in this folder!
    pause
    exit /b 1
)

echo Packing into prefix-mod-1.0.0.jar...
jar cf prefix-mod-1.0.0.jar -C out .

rmdir /s /q "src" "out" 2>nul
echo ==========================================
echo DONE! prefix-mod-1.0.0.jar is ready!
echo ==========================================
pause
