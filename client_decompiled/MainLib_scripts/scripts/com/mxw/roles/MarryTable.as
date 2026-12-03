package com.mxw.roles
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.data.marry.MarryTableInfo;
   import com.mxw.map.data.Foothold;
   import com.mxw.roles.avatar.MarryTableSprite;
   import com.mxw.roles.avatar.RoleNamePane;
   import com.mxw.roles.enums.MobAction;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import flash.events.MouseEvent;
   
   public class MarryTable extends AbstractLifeObject
   {
      
      private var _type:int;
      
      private var _spawnInfo:MarryTableInfo;
      
      private var _namePane:RoleNamePane = null;
      
      public function MarryTable(param1:MarryTableInfo)
      {
         super();
         this._spawnInfo = param1;
         this._type = param1.marry_type;
         this.initializeLook();
      }
      
      override protected function onMouseSelect(param1:MouseEvent) : void
      {
         API.targetHandler.viewTarget = this;
      }
      
      private function getTableName() : String
      {
         var _loc1_:String = MarryTableManager.marryName[this._type - 1];
         return CN.replaceString(LangUtil.get("MARRY_CANJIA_NAMETF"),this._spawnInfo.mPlayer_name,this._spawnInfo.nPlayer_name,_loc1_);
      }
      
      override public function globalClick() : void
      {
         if(this.canPlayerTalkToMe())
         {
            API.marryTableHandler.tbRequestCanJiaMarryTable(this.info.marryTable_id);
            this.onMouseSelect(null);
         }
         else
         {
            API.player.pathFind(x,y - 20,this.objectId,false);
         }
      }
      
      override protected function createAnimation() : void
      {
         animation = new MarryTableSprite();
         addChild(animation);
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
               MobMouseOverEffectSkin.y = -this.mAnimation.tableBmdHeight;
               addChild(MobMouseOverEffectSkin);
            }
            _nowshowTargetEffect = param1;
         }
      }
      
      override public function showMouseOverEffect(param1:Boolean) : void
      {
         super.showMouseOverEffect(param1);
      }
      
      public function get info() : MarryTableInfo
      {
         return this._spawnInfo;
      }
      
      protected function initializeLook() : void
      {
         this.mAnimation.skin = this._type - 1;
         this.mAnimation.setAction(MobAction.stand,false);
         var _loc1_:uint = 4059383;
         if(this._type == MarryTableManager.MARRY_PUTONG)
         {
            _loc1_ = UIConfig.UI_WHITE;
         }
         else if(this._type == MarryTableManager.MARRY_FUGUI)
         {
            _loc1_ = UIConfig.UI_BLUE;
         }
         else if(this._type == MarryTableManager.MARRY_HAOMEN)
         {
            _loc1_ = UIConfig.UI_PINK;
         }
         this._namePane = new RoleNamePane(_loc1_);
         this._namePane.text = this.getTableName();
         addChild(this._namePane);
         this._namePane.y = 20;
         this._namePane.mouseChildren = this._namePane.mouseEnabled = false;
      }
      
      public function canPlayerTalkToMe() : Boolean
      {
         return Math.abs(API.player.x - this.x) < 100 && Math.abs(API.player.y - this.y) < 50;
      }
      
      public function showDetailWindowOnMe() : void
      {
         var _loc1_:Object = {};
         _loc1_.id = this._type - 1;
         _loc1_.type = 5;
         _loc1_.name = this.getTableName();
         _loc1_.level = "";
         API.ui.content.setDOShow2(API.ui.content.detailsWindow,true);
         API.ui.content.detailsWindow.setData(_loc1_);
      }
      
      public function get mAnimation() : MarryTableSprite
      {
         return animation as MarryTableSprite;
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
         if(!inLayerNow && currFoothold != null)
         {
            ALayerManager.getInstance().getALayer(currFoothold.index1).addChild(this);
         }
         if(!API.world.maploading)
         {
            if(_controller)
            {
               _controller.tick(param1);
            }
            tickAnimation(param1);
         }
      }
      
      override public function set currFoothold(param1:Foothold) : void
      {
         super.currFoothold = param1;
         if(param1 != null)
         {
            floor = param1.floor;
         }
      }
   }
}

