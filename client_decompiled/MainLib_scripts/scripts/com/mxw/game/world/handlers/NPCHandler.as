package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.enums.Direction;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.npc.NPCSpawnInfo;
   import com.mxw.game.client.Client;
   import com.mxw.map.Map;
   import com.mxw.roles.Character;
   import com.mxw.roles.NPC;
   import com.mxw.roles.avatar.NPCSprite;
   import com.mxw.roles.controllers.NpcController;
   import com.mxw.roles.enums.MovementAction;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class NPCHandler extends AbstractHandler
   {
      
      private static var _instance:NPCHandler;
      
      private static const _logger:ILogger = Log.getLogger("NPCHandler");
      
      public static const AUTO_SPEAK_X_DISTANT:int = 100;
      
      public static const AUTO_SPEAK_Y_DISTANT:int = 100;
      
      protected var _items:Dictionary = new Dictionary();
      
      public var _debug_npc:Boolean = false;
      
      public function NPCHandler()
      {
         super();
      }
      
      public static function getInstance() : NPCHandler
      {
         if(_instance == null)
         {
            _instance = InstanceManager.createSingletonInstance(NPCHandler);
         }
         return _instance;
      }
      
      private function onNpcSpriteComplete(param1:Event) : void
      {
         var _loc2_:NPCSprite = param1.currentTarget as NPCSprite;
         _loc2_.removeEventListener(Event.COMPLETE,this.onNpcSpriteComplete);
         _loc2_.npcAction = _loc2_.allActions[0];
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:* = undefined;
         for each(_loc2_ in this._items)
         {
            _loc2_.tick(param1);
         }
      }
      
      public function get items() : Dictionary
      {
         return this._items;
      }
      
      private function onclickQuestNpc(param1:MouseEvent) : void
      {
         var _loc2_:NPC = NPCSprite(param1.currentTarget).parent as NPC;
         _loc2_.globalClick();
      }
      
      public function getObjIdByNpcId(param1:int) : int
      {
         var _loc2_:NPC = null;
         for each(_loc2_ in this._items)
         {
            if(_loc2_.npcSprite.skin == param1)
            {
               return _loc2_.objectId;
            }
         }
         return 0;
      }
      
      public function canTalkToNpc(param1:int) : Boolean
      {
         var _loc2_:NPC = this._items[param1];
         if(Boolean([MovementAction.STAND,MovementAction.WALK,MovementAction.SIT0,MovementAction.SIT1].indexOf(API.player.movementAction) != -1) && Boolean(API.player.grounded) && Boolean(API.player.landed) && API.player.currFoothold != null)
         {
            if(_loc2_)
            {
               return _loc2_.canPlayerTalkToMe();
            }
         }
         return false;
      }
      
      public function speakToNearestNpc() : void
      {
         var _loc2_:NPC = null;
         var _loc5_:* = undefined;
         var _loc6_:NPC = null;
         var _loc7_:int = 0;
         var _loc1_:int = 0;
         var _loc3_:int = int.MAX_VALUE;
         var _loc4_:Character = API.player;
         for(_loc5_ in this._items)
         {
            _loc6_ = this._items[_loc5_];
            if(Math.abs(_loc6_.y - _loc4_.y) <= AUTO_SPEAK_Y_DISTANT)
            {
               if(!(_loc4_.direction == Direction.LEFT && (_loc6_.x > _loc4_.x || _loc6_.x < _loc4_.x - AUTO_SPEAK_X_DISTANT)))
               {
                  if(!(_loc4_.direction == Direction.RIGHT && (_loc6_.x < _loc4_.x || _loc6_.x > _loc4_.x + AUTO_SPEAK_X_DISTANT)))
                  {
                     _loc7_ = _loc6_.x - _loc4_.x;
                     if(_loc7_ < _loc3_)
                     {
                        _loc3_ = _loc7_;
                        _loc1_ = _loc5_;
                        _loc2_ = _loc6_;
                     }
                  }
               }
            }
         }
         if(_loc1_ != 0)
         {
            this.talkToNPC(_loc1_);
            Client.getInstance().requestNPCTalk(_loc1_);
            this.directionNPC(_loc1_);
         }
      }
      
      public function directionNPC(param1:int) : void
      {
         var _loc2_:NPC = this.items[param1];
         if(_loc2_)
         {
            _loc2_.direction = _loc2_.x > API.player.x ? Direction.LEFT : Direction.RIGHT;
         }
      }
      
      public function updateQuestStatusPacket(param1:int, param2:int) : void
      {
         var _loc3_:NPC = this._items[param1];
         if(_loc3_)
         {
            _loc3_.setQuestStatus(param2);
            SmallMapHandler.getInstance().setNpcStatus(param1,param2,0);
         }
      }
      
      public function addItem(param1:NPCSpawnInfo) : void
      {
         var _loc2_:NPC = null;
         if(this._debug_npc)
         {
            return;
         }
         if(this._items[param1.objectId])
         {
            return;
         }
         _loc2_ = new NPC();
         _loc2_.controller = new NpcController();
         _loc2_.currFootholdId = param1.foothold;
         if(_loc2_.currFoothold)
         {
            Map.getInstance().mapRender.getLayer(_loc2_.currFoothold.index1).addChild(_loc2_);
         }
         _loc2_.npcSprite.skin = param1.npcId;
         if(_loc2_.npcSprite.allActions)
         {
            _loc2_.npcSprite.npcAction = _loc2_.npcSprite.allActions[0];
         }
         else
         {
            _loc2_.npcSprite.addEventListener(Event.COMPLETE,this.onNpcSpriteComplete,false,0,true);
         }
         _loc2_.npcSprite.renderReplace();
         _loc2_.npcSprite.play();
         _loc2_.objectId = param1.objectId;
         _loc2_.x = param1.position.x;
         _loc2_.y = param1.position.y;
         _loc2_.npcSprite.addEventListener(MouseEvent.CLICK,this.onclickQuestNpc,false,0,true);
         this._items[_loc2_.objectId] = _loc2_;
      }
      
      public function removeItem(param1:int) : void
      {
         var _loc2_:NPC = this._items[param1];
         if(_loc2_)
         {
            if(API.targetHandler.curTarget == _loc2_)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == _loc2_)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == _loc2_)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            ALayerManager.getInstance().removeChild(_loc2_);
            API.smallMapHandler.removeNPC(param1);
            if(_loc2_ == API.world.globalOverTarget)
            {
               _loc2_.handleOutMe();
            }
            _loc2_.removeAllPane();
            if(_loc2_.npcSprite.hasEventListener(Event.COMPLETE))
            {
               _loc2_.npcSprite.removeEventListener(Event.COMPLETE,this.onNpcSpriteComplete);
            }
            if(_loc2_.npcSprite.hasEventListener(MouseEvent.CLICK))
            {
               _loc2_.npcSprite.removeEventListener(MouseEvent.CLICK,this.onclickQuestNpc);
            }
            delete this._items[param1];
            _loc2_ = null;
         }
         else
         {
            _logger.debug("npc removed failure, no such objectId = {0}",param1);
         }
      }
      
      public function talkToNPC(param1:int) : void
      {
         var _loc2_:NPC = this._items[param1];
         TargetHandler.getInstance().viewTarget = _loc2_;
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         for(_loc1_ in this._items)
         {
            this.removeItem(_loc1_);
         }
      }
   }
}

