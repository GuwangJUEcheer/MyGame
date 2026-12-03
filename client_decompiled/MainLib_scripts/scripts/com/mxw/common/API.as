package com.mxw.common
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.InteractiveObject;
   import flash.display.Stage;
   import mx.resources.IResourceManager;
   import mx.resources.ResourceManager;
   
   public class API
   {
      
      public static var stage:Stage;
      
      private static var _game:*;
      
      public static var swfCal:*;
      
      public function API()
      {
         super();
      }
      
      public static function get pvpHandler() : *
      {
         return world.pvpHandler;
      }
      
      public static function get healHandler() : *
      {
         return world.healHandler;
      }
      
      public static function get mapTipHandler() : *
      {
         return world.mapTipHandler;
      }
      
      public static function get attackHandler() : *
      {
         return world.attackHandler;
      }
      
      public static function get lianzhanHandler() : *
      {
         return world.lianzhanHandler;
      }
      
      public static function get dropItemHandler() : *
      {
         return world.dropItemHandler;
      }
      
      public static function resetFocus(param1:InteractiveObject = null) : void
      {
         param1 ||= stage;
         if(stage)
         {
            stage.focus = param1;
         }
      }
      
      public static function get client() : *
      {
         return game.client;
      }
      
      public static function get soundPlayer() : *
      {
         return world.soundPlayer;
      }
      
      public static function get relationShipHandler() : *
      {
         return world.relationShipHandler;
      }
      
      public static function get ui() : *
      {
         return game.ui;
      }
      
      public static function get waiGuaHandler() : *
      {
         return world.waiGuaHandler;
      }
      
      public static function get monsterHandler() : *
      {
         return world.monsterHandler;
      }
      
      public static function get world() : *
      {
         return game.world;
      }
      
      public static function get sysResManager() : IResourceManager
      {
         return ResourceManager.getInstance();
      }
      
      public static function get skillHandler() : *
      {
         return world.skillHandler;
      }
      
      public static function get map() : *
      {
         return world.map;
      }
      
      public static function get dataCenter() : *
      {
         return game.dataCenter;
      }
      
      public static function get characterHandler() : *
      {
         return world.characterHandler;
      }
      
      public static function get petManage() : *
      {
         return dataCenter.petDataManager;
      }
      
      public static function get gameKey() : *
      {
         return game.gameKey;
      }
      
      public static function get player() : *
      {
         return world.player;
      }
      
      public static function get npcHandler() : *
      {
         return world.npcHandler;
      }
      
      public static function get damageHandler() : *
      {
         return world.damageHandler;
      }
      
      public static function get petHandler() : *
      {
         return world.petHandler;
      }
      
      public static function get customHander() : *
      {
         return world.customHandler;
      }
      
      public static function get marryTableHandler() : *
      {
         return world.marryTableHandler;
      }
      
      public static function get mp3Player() : *
      {
         return world.mp3Player;
      }
      
      public static function get game() : *
      {
         if(_game == null)
         {
            _game = InstanceManager.createSingletonInstance("com.mxw.game.Game");
         }
         return _game;
      }
      
      public static function get smallMapHandler() : *
      {
         return world.smallMapHandler;
      }
      
      public static function get guajiHandler() : *
      {
         return world.guajiHandler;
      }
      
      public static function get targetHandler() : *
      {
         return world.targetHandler;
      }
      
      public static function get overheadLayer() : *
      {
         return world.map.overheadLayer;
      }
      
      public static function get flagHandler() : *
      {
         return world.flagHandler;
      }
   }
}

