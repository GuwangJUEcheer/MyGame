package com.mxw.uifl.controls.activity
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.setTimeout;
   
   public class ActivityPaneCell extends Sprite
   {
      
      private var selectedBg:Sprite;
      
      private var _data:Object;
      
      private var reqLevelText:MLabel;
      
      private var nameText:MLabel;
      
      private var timeText:MLabel;
      
      private var countText:MLabel;
      
      private var npcText:MLabel;
      
      private var overBg:Sprite;
      
      private var _selected:Boolean;
      
      public function ActivityPaneCell()
      {
         super();
         this.createUI();
      }
      
      private function __onMouseOut(param1:MouseEvent) : void
      {
         this.overBg.visible = false;
         removeEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut);
      }
      
      private function destroyTf() : void
      {
         this.timeText.text = "";
         this.nameText.text = "";
         this.reqLevelText.text = "";
         this.npcText.htmlText = "";
         this.countText.text = "";
      }
      
      private function createUI() : void
      {
         var _loc1_:int = 0;
         this.selectedBg = new MSelected_background1();
         this.selectedBg.width = 560;
         this.selectedBg.height = 24;
         this.selectedBg.visible = false;
         addChild(this.selectedBg);
         this.overBg = new MSelected_background1();
         this.overBg.width = 560;
         this.overBg.height = 24;
         this.overBg.visible = false;
         addChild(this.overBg);
         this.timeText = this.createTF(95);
         this.timeText.y = 3;
         _loc1_ += this.timeText.width;
         this.nameText = this.createTF(150);
         this.nameText.x = _loc1_;
         this.nameText.y = 3;
         _loc1_ += this.nameText.width;
         this.reqLevelText = this.createTF(80);
         this.reqLevelText.x = _loc1_;
         this.reqLevelText.y = 3;
         _loc1_ += this.reqLevelText.width;
         this.npcText = this.createTF(105);
         this.npcText.color = UIConfig.UI_GREEN;
         this.npcText.x = _loc1_;
         this.npcText.y = 3;
         _loc1_ += this.npcText.width;
         this.countText = this.createTF(130);
         this.countText.color = UIConfig.UI_GREEN;
         this.countText.x = _loc1_;
         this.countText.y = 3;
         addChild(this.timeText);
         addChild(this.nameText);
         addChild(this.reqLevelText);
         addChild(this.npcText);
         addChild(this.countText);
         addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver,false,0,true);
      }
      
      private function __gotoNPC(param1:MouseEvent) : void
      {
         API.characterHandler.MovePlayerToNpc(this._data.npc.npcid);
      }
      
      private function __onMouseOver(param1:MouseEvent) : void
      {
         this.overBg.visible = true;
         addEventListener(MouseEvent.MOUSE_OUT,this.__onMouseOut,false,0,true);
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         this.destroyTf();
         if(param1.isFuBen == 0)
         {
            this.timeText.color = this.nameText.color = this.reqLevelText.color = this.countText.color = UIConfig.UI_ORANGE;
         }
         else
         {
            this.timeText.color = this.nameText.color = this.reqLevelText.color = this.countText.color = UIConfig.UI_BLUE;
         }
         this.timeText.text = param1.time;
         this.nameText.text = param1.name;
         if(param1.reqLevel > API.dataCenter.stats.level)
         {
            this.reqLevelText.color = 16711680;
         }
         var _loc2_:String = param1.reqLevel == 0 ? CN.ACTIVITY_NO_LIMIT_LEVEL : param1.reqLevel;
         this.reqLevelText.text = _loc2_;
         var _loc3_:String = "";
         if(param1.npc.npcid == 0)
         {
            _loc3_ = CN.ACTIVITY_NO_NPC;
         }
         else
         {
            _loc3_ = StringTool.getNpcString(param1.npc.npcid);
            this.npcText.addEventListener(MouseEvent.CLICK,this.__gotoNPC,false,0,true);
         }
         this.npcText.htmlText = "<a href=\"#\"><u>" + _loc3_ + "</a>";
         this.countText.text = param1.meiriCount;
      }
      
      private function createTF(param1:int) : MLabel
      {
         var format:TextFormat = null;
         var tf:MLabel = null;
         var w:int = param1;
         format = new TextFormat();
         format.align = TextFormatAlign.CENTER;
         tf = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         setTimeout(function():void
         {
            tf.textField.defaultTextFormat = format;
            tf.textField.setTextFormat(format);
         },100);
         tf.adjustContent = false;
         tf.width = w;
         tf.height = 18;
         return tf;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         this.selectedBg.visible = param1;
         if(param1)
         {
            removeEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver);
         }
         else
         {
            addEventListener(MouseEvent.MOUSE_OVER,this.__onMouseOver,false,0,true);
         }
      }
   }
}

