package com.mxw.game
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyManager;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.QuestMobItemUpdateTip;
   import com.mxw.game.client.Client;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import p.logging.Log;
   import p.logging.targets.TraceTarget;
   
   public class Game extends MovieClip
   {
      
      public var client:Client;
      
      public var gameKey:GameKey;
      
      private var hasLogin:Boolean = false;
      
      public var world:World;
      
      public var ui:UI;
      
      public var clickStageHint:MovieClip;
      
      public var dataCenter:DataCenter;
      
      public function Game()
      {
         super();
         addEventListener(Event.ADDED_TO_STAGE,this.start);
      }
      
      public static function getInstance() : Game
      {
         return InstanceManager.createSingletonInstance(Game);
      }
      
      private function start(param1:Event) : void
      {
         Log.addTarget(new TraceTarget());
         KeyManager.getInstance().initRoot(stage);
         this.gameKey = GameKey.getInstance();
         this.create();
      }
      
      public function login() : void
      {
         if(null != Config.DEBUG_USERNAME)
         {
            Config.TO_LOGIN_FROM_PAGE = false;
            this.client.login();
         }
         else if(Config.TO_LOGIN_FROM_PAGE)
         {
            this.client.login();
         }
         this.hasLogin = true;
      }
      
      public function loadMapRes(param1:int) : void
      {
         if(this.world)
         {
            this.world.loadMapSource(param1);
         }
      }
      
      private function onResizeHand(param1:Event) : void
      {
         Config.STAGE_WIDTH = this.stage.stageWidth;
         Config.STAGE_HEIGHT = this.stage.stageHeight;
         if(this.stage.stageWidth > Config.STAGE_MAX_WIDTH)
         {
            Config.STAGE_WIDTH = Config.STAGE_MAX_WIDTH;
         }
         if(this.stage.stageHeight > Config.STAGE_HEIGHT)
         {
            Config.STAGE_HEIGHT = Config.STAGE_MAX_HEIGHT;
         }
         if(this.stage.stageWidth < Config.STAGE_MIN_WIDTH)
         {
            Config.STAGE_WIDTH = Config.STAGE_MIN_WIDTH;
         }
         if(this.stage.stageHeight < Config.STAGE_MIN_HEIGHT)
         {
            Config.STAGE_HEIGHT = Config.STAGE_MIN_HEIGHT;
         }
         this.world.resizeHandler();
         this.ui.resize();
      }
      
      private function worldClickHandler(param1:MouseEvent) : void
      {
         API.resetFocus();
      }
      
      protected function create() : void
      {
         API.swfCal = SwfCal.getInstance();
         this.dataCenter = DataCenter.getInstance();
         this.client = Client.getInstance();
         this.world = World.getInstance();
         addChild(this.world);
         this.ui = UI.getInstance();
         addChild(this.ui.content);
         API.smallMapHandler.checkSmallMapWindowInited();
         this.world.addEventListener(MouseEvent.CLICK,this.worldClickHandler);
         this.world.focusRect = false;
         this.world.tabChildren = false;
         this.world.tabEnabled = false;
         QuestMobItemUpdateTip.getInstance().container = this;
         API.stage.addEventListener(Event.RESIZE,this.onResizeHand);
      }
   }
}

