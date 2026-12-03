package com.mxw.uifl.controls.copy
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.display.MSprite;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseLoading;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class BailianCell extends MSprite
   {
      
      protected var _level:int;
      
      private var _nameTextFormat:TextFormat;
      
      protected var _copyId:int;
      
      private var btnTfTextFormat:TextFormat;
      
      public var lackMc:Sprite;
      
      protected var _isComplete:Boolean = false;
      
      protected var data:*;
      
      public var itemIcon:Sprite;
      
      public var background:Sprite;
      
      public var selectedBg:Sprite;
      
      private var lockBg:UISwfMovieClipAgent;
      
      private var uiswfBg:UISwfMovieClipAgent;
      
      public var btnTf:TextField;
      
      private var uiswfSelectBg:UISwfMovieClipAgent;
      
      public var _name:TextField;
      
      public var isLock:Boolean = true;
      
      private var icon:MovieClip;
      
      private var toolTip:MToolTip;
      
      public function BailianCell()
      {
         super();
         this.init();
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function set level(param1:int) : void
      {
         this._level = param1;
      }
      
      private function init() : void
      {
         this.background = new Sprite();
         addChild(this.background);
         this.lackMc = new Sprite();
         addChild(this.lackMc);
         this.selectedBg = new Sprite();
         addChild(this.selectedBg);
         BaseLoading.showLoading(this,84,81,new Point(0,0));
         this.uiswfBg = new UISwfMovieClipAgent("UISwf_BailianCopy_cellBackground",true);
         this.uiswfBg.mcIgnoreLoading.mouseEnabled = false;
         this.background.addChild(this.uiswfBg.mcIgnoreLoading);
         if(this.uiswfBg.isContentReady)
         {
            this._isComplete = true;
         }
         this.uiswfBg.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.isBgComplete);
         this.uiswfSelectBg = new UISwfMovieClipAgent("UISwf_BailianCopy_selectedBg",true);
         this.selectedBg.addChild(this.uiswfSelectBg.mcIgnoreLoading);
         this.uiswfSelectBg.mcIgnoreLoading.mouseEnabled = false;
         this.lockBg = new UISwfMovieClipAgent("UISwf_BailianCopy_Lack",true);
         this.lackMc.addChild(this.lockBg.mcIgnoreLoading);
         this.lockBg.mcIgnoreLoading.mouseEnabled = false;
         buttonMode = true;
         this._nameTextFormat = new TextFormat();
         this._nameTextFormat.size = 12;
         this._nameTextFormat.color = 16630681;
         this._name = new TextField();
         this._name.x = 0;
         this._name.y = 84;
         this._name.width = 84;
         this._name.height = 18;
         this._name.autoSize = TextFieldAutoSize.CENTER;
         this._name.setTextFormat(this._nameTextFormat);
         this._name.defaultTextFormat = this._nameTextFormat;
         addChild(this._name);
         this._name.filters = BaseUtil.getGlowFilter();
         this.btnTfTextFormat = new TextFormat();
         this.btnTfTextFormat.size = 12;
         this.btnTfTextFormat.color = 16777215;
         this.btnTf = new TextField();
         this.btnTf.x = 21;
         this.btnTf.y = 64;
         this.btnTf.width = 43;
         this.btnTf.height = 18;
         this.btnTf.autoSize = TextFieldAutoSize.CENTER;
         this.btnTf.setTextFormat(this.btnTfTextFormat);
         this.btnTf.defaultTextFormat = this.btnTfTextFormat;
         addChild(this.btnTf);
         this.itemIcon = new Sprite();
         this.itemIcon.x = 0;
         this.itemIcon.y = 0;
         addChild(this.itemIcon);
         this.selectedBg.mouseEnabled = this._name.mouseEnabled = this.btnTf.mouseEnabled = this.background.mouseEnabled = this.itemIcon.mouseEnabled = this.lackMc.mouseEnabled = false;
         this.background.visible = this.selectedBg.visible = this._name.visible = this.btnTf.visible = this.itemIcon.visible = false;
         this.lackMc.visible = true;
         addEventListener(MSpriteEvent.MSPRITE_MOVE,this.move_Handler,false,0,true);
      }
      
      public function get lack() : Boolean
      {
         return this.isLock;
      }
      
      private function setBtnTip() : void
      {
         var _loc1_:String = CN.replaceString(LangUtil.get("BAILIAN_CELL_TIPS"),this.data.name,StringTool.getMobString(this.data["A"].bossid),this.data["A"].point,this.data.gainAp);
         this.toolTip = MToolTipText.createToolTip(PopUpMananger.stage,this,_loc1_);
      }
      
      override public function get height() : Number
      {
         return 100;
      }
      
      public function setValue(param1:Object, param2:int, param3:int = -1) : void
      {
         this.removeData();
         this.data = param1;
         this._level = param2;
         this._copyId = param3;
         if(this._isComplete)
         {
            this.startSetData();
         }
      }
      
      public function setFilters(param1:Boolean) : void
      {
         if(param1)
         {
            this.itemIcon.filters = null;
            addEventListener(MSpriteEvent.MSPRITE_MOVE,this.move_Handler,false,0,true);
            mouseEnabled = mouseChildren = true;
         }
         else
         {
            this.itemIcon.filters = Style.getDisableFilter();
            mouseEnabled = mouseChildren = false;
            removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.move_Handler);
         }
      }
      
      public function set lack(param1:Boolean) : void
      {
         this.isLock = this.lackMc.visible = param1;
      }
      
      public function getValue() : *
      {
         return this.data;
      }
      
      private function move_Handler(param1:MSpriteEvent) : void
      {
         if(!this.isLock && this._isComplete)
         {
            this.selectedBg.visible = true;
            addEventListener(MSpriteEvent.MSPRITE_OUT,this.out_Handler,false,0,true);
         }
      }
      
      public function removeToolTip() : void
      {
         if(this.toolTip)
         {
            this.toolTip.removeTip();
            this.toolTip = null;
         }
      }
      
      private function out_Handler(param1:MSpriteEvent) : void
      {
         this.selectedBg.visible = false;
         removeEventListener(MSpriteEvent.MSPRITE_OUT,this.out_Handler);
      }
      
      override public function get width() : Number
      {
         return 84;
      }
      
      public function removeData() : void
      {
         while(this.itemIcon.numChildren > 0)
         {
            this.itemIcon.removeChildAt(0);
         }
         this.removeToolTip();
         this.icon = null;
         this._name.text = "";
      }
      
      public function set copyId(param1:int) : void
      {
         this._copyId = param1;
      }
      
      private function isBgComplete(param1:Event) : void
      {
         BaseLoading.hideLoading(this);
         this._isComplete = true;
         if(Boolean(this.data) && Boolean(this._level))
         {
            this.startSetData();
         }
      }
      
      protected function startSetData() : void
      {
         var _loc1_:int = 0;
         var _loc2_:PortraitHead = null;
         BaseLoading.hideLoading(this);
         if(!this.isLock)
         {
            _loc1_ = int(this.data["A"].bossid);
            if(Object(this.data).hasOwnProperty("name"))
            {
               this._name.text = this.data.name;
            }
            this.btnTf.text = CN.replaceString(CN.CHAPTER,this._level);
            this.setBtnTip();
            _loc2_ = new PortraitHead(true,-1,-1,PortraitHead.TYPE_MONSTER);
            _loc2_.skin = _loc1_;
            _loc2_.x = 84 >> 1;
            _loc2_.y = (81 >> 1) - 4;
            this.itemIcon.addChild(_loc2_);
            this.background.visible = this._name.visible = this.btnTf.visible = this.itemIcon.visible = !this.isLock;
         }
      }
      
      public function get copyId() : int
      {
         return this._copyId;
      }
   }
}

