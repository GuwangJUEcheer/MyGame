package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.common.ui.aLayer.ALayerType;
   import com.mxw.roles.avatar.NPCSprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   
   public class NPC extends AbstractLifeObject
   {
      
      public function NPC()
      {
         super();
         this.mouseEnabled = false;
         this.animation.mouseEnabled = false;
      }
      
      override protected function onMouseSelect(param1:MouseEvent) : void
      {
         API.targetHandler.curTarget = this;
         API.targetHandler.viewTarget = this;
         this.showDetailWindowOnMe();
      }
      
      override protected function checkCollision(param1:int) : void
      {
      }
      
      override public function showViewTargetEffect(param1:Boolean) : void
      {
         if(param1 != _nowshowTargetEffect)
         {
            _nowshowTargetEffect = param1;
            if(!_nowshowTargetEffect)
            {
               removeChild(MobMouseOverEffectSkin);
            }
            else
            {
               MobMouseOverEffectSkin.x = 0;
               MobMouseOverEffectSkin.y = -animation.interactiveSprite.height - 8;
               addChild(MobMouseOverEffectSkin);
            }
         }
      }
      
      override public function globalClick() : void
      {
         if(this.canPlayerTalkToMe())
         {
            API.npcHandler.talkToNPC(objectId);
            API.client.requestNPCTalk(objectId);
            API.npcHandler.directionNPC(objectId);
            this.onMouseSelect(null);
         }
         else
         {
            API.player.pathFind(x,y - 5,this.npcSprite.skin,false);
         }
      }
      
      public function get npcSprite() : NPCSprite
      {
         return animation as NPCSprite;
      }
      
      override public function tickAnimation(param1:int) : void
      {
         if(pause)
         {
            return;
         }
         super.tickAnimation(param1);
      }
      
      override protected function createAnimation() : void
      {
         animation = new NPCSprite();
         addChild(animation);
      }
      
      override public function get aLayerType() : int
      {
         return ALayerType.RANKNPC;
      }
      
      public function removeAllPane() : void
      {
         this.npcSprite.removeAllPane();
      }
      
      override public function showMouseOverEffect(param1:Boolean) : void
      {
         if(param1)
         {
            CursorManager.getInstance().showCursor("NpcMouseOverEffect_Skin");
            (animation as NPCSprite).charItem.filters = [new GlowFilter(16777215,1,6,6,5)];
         }
         else
         {
            CursorManager.getInstance().hideCursor("NpcMouseOverEffect_Skin");
            (animation as NPCSprite).charItem.filters = [];
         }
      }
      
      public function canPlayerTalkToMe() : Boolean
      {
         return Math.abs(API.player.x - this.x) < 100 && Math.abs(API.player.y - this.y) < 50;
      }
      
      override public function set y(param1:Number) : void
      {
         super.y = param1;
         this.npcSprite.cy = param1;
      }
      
      public function showDetailWindowOnMe() : void
      {
         var _loc1_:Object = {};
         _loc1_.id = this.npcSprite.skin;
         _loc1_.type = 2;
         _loc1_.name = StringTool.getNpcString(this.npcSprite.skin);
         _loc1_.level = "？";
         API.ui.content.setDOShow2(API.ui.content.detailsWindow,true);
         API.ui.content.detailsWindow.setData(_loc1_);
      }
      
      override public function set x(param1:Number) : void
      {
         super.x = param1;
         this.npcSprite.cx = param1;
      }
      
      public function setQuestStatus(param1:int) : void
      {
         this.npcSprite.setQuestStatus(param1);
      }
      
      override public function tick(param1:int) : void
      {
         if(DisplayUtil.outOfStage(this,false))
         {
            if(API.targetHandler.curTarget == this)
            {
               API.targetHandler.curTarget = null;
            }
            if(API.targetHandler.viewTarget == this)
            {
               API.targetHandler.viewTarget = null;
            }
            if(API.targetHandler.mouseOverTarget == this)
            {
               API.targetHandler.mouseOverTarget = null;
            }
            if(inLayerNow)
            {
               ALayerManager.getInstance().removeChild(this);
            }
            return;
         }
         if(!inLayerNow && Boolean(currFoothold))
         {
            ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this);
         }
         if(!API.world.maploading)
         {
            if(_controller)
            {
               _controller.tick(param1);
            }
            this.tickAnimation(param1);
         }
      }
   }
}

