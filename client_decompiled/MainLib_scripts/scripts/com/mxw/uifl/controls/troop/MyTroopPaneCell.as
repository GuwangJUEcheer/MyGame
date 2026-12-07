package com.mxw.uifl.controls.troop
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class MyTroopPaneCell extends Sprite
   {
      
      public var selectedBg:Sprite;
      
      public var portraitBg:Sprite;
      
      private var _data:Object;
      
      private var _background:DisplayObject;
      
      public var levelText:MGlowLabel;
      
      public var leaderText:MGlowLabel;
      
      public var nameText:MGlowLabel;
      
      private var _icon:PortraitHead;
      
      public var mapText:MGlowLabel;
      
      public var mouseOverBg:Sprite;
      
      public function MyTroopPaneCell()
      {
         super();
         this.createChildren();
      }
      
      public function updateLevel(param1:int) : void
      {
         this._data.level = param1;
         this.levelText.text = CN.CHARACTOR_LEVEL + "：" + param1;
      }
      
      public function removeData() : void
      {
         this.removeListener();
         this._data = null;
         if(this._icon)
         {
            this.portraitBg.removeChild(this._icon);
            this.portraitBg.filters = null;
            this._icon = null;
         }
         this.selectedBg.visible = this.mouseOverBg.visible = false;
         this.nameText.text = this.levelText.text = this.mapText.text = this.leaderText.text = "";
      }
      
      private function __onMouseOverHandler(param1:MouseEvent) : void
      {
         this.mouseOverBg.visible = true;
      }
      
      public function updateMap(param1:int) : void
      {
         this._data.mapId = param1;
         this.mapText.text = "【" + StringTool.getMapString(param1) + "】";
      }
      
      private function removeListener() : void
      {
         removeEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOverHandler);
         removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOutHandler);
      }
      
      private function createChildren() : void
      {
         this._background = new MPane_background();
         this._background.width = 241;
         this._background.height = 64;
         addChild(this._background);
         this.mouseOverBg = new MSelected_background1();
         this.mouseOverBg.width = this._background.width;
         this.mouseOverBg.height = this._background.height;
         addChild(this.mouseOverBg);
         this.selectedBg = new MSelected_background1();
         this.selectedBg.width = this._background.width;
         this.selectedBg.height = this._background.height;
         addChild(this.selectedBg);
         this.portraitBg = new MGrid_background();
         this.portraitBg.width = this.portraitBg.height = 54;
         this.portraitBg.x = this.portraitBg.y = 5;
         addChild(this.portraitBg);
         this.nameText = new MGlowLabel();
         this.nameText.adjustContent = false;
         this.nameText.width = 140;
         this.nameText.color = UIConfig.UI_ORANGE;
         this.nameText.setPosition(60,6);
         addChild(this.nameText);
         this.levelText = new MGlowLabel();
         this.levelText.adjustContent = false;
         this.levelText.width = 175;
         this.levelText.color = UIConfig.UI_WHITE;
         this.levelText.setPosition(60,22);
         addChild(this.levelText);
         this.mapText = new MGlowLabel();
         this.mapText.adjustContent = false;
         this.mapText.width = 175;
         this.mapText.color = UIConfig.UI_WHITE;
         this.mapText.setPosition(60,38);
         addChild(this.mapText);
         this.leaderText = new MGlowLabel();
         this.leaderText.adjustContent = false;
         this.leaderText.width = 175;
         this.leaderText.align = "right";
         this.leaderText.color = UIConfig.UI_GREEN;
         this.leaderText.setPosition(60,6);
         addChild(this.leaderText);
         buttonMode = true;
         this.selectedBg.visible = this.mouseOverBg.visible = false;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function __onMouseOutHandler(param1:MouseEvent) : void
      {
         this.mouseOverBg.visible = false;
      }
      
      private function addListener() : void
      {
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOverHandler,false,0,true);
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOutHandler,false,0,true);
      }
      
      public function setCaptain(param1:Boolean) : void
      {
         this._data.isCaptain = param1;
         this.leaderText.text = param1 ? CN.TROOP_NEAR_LEADER_LABEL : "";
      }
      
      public function setData(param1:Object) : void
      {
         this.removeData();
         this.addListener();
         this._data = param1;
         if(param1.face > 0)
         {
            this._icon = new PortraitHead(true,this.portraitBg.width - 5,this.portraitBg.height - 5,PortraitHead.TYPE_CHAR);
            this._icon.skin = param1.face;
            if(this._icon)
            {
               this._icon.x = this.portraitBg.width - this._icon.width >> 1;
               this._icon.y = this.portraitBg.height - this._icon.height >> 1;
               this.portraitBg.addChild(this._icon);
            }
         }
         this.nameText.text = param1.name;
         this.updateLevel(param1.level);
         this.updateMap(param1.mapId);
         this.setCaptain(param1.isCaptain);
         this.portraitBg.filters = param1.isOnline ? null : Style.getDisableFilter();
      }
   }
}

