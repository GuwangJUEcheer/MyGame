package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.listClasses.ICellRenderer;
   import fl.controls.listClasses.ListData;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class RongYuItemCell extends Sprite implements ICellRenderer
   {
      
      public var icon:MovieClip;
      
      protected var _data:Object;
      
      public var itemNameText:MLabel;
      
      public var salePriceText:MLabel;
      
      protected var _itemDatInfo:Object;
      
      public var itemIcon:Sprite;
      
      private var _height:Number = 62;
      
      private var _listData:ListData;
      
      public var iteminfoBox:Box;
      
      public var itemInfo:TextField;
      
      public var saleLabel:MLabel;
      
      public var buyBtn:MButton3;
      
      private var _selected:Boolean;
      
      public function RongYuItemCell()
      {
         var _loc1_:Sprite = null;
         super();
         this.itemIcon = new MGrid_background();
         this.itemIcon.x = 10;
         this.itemIcon.y = 10;
         addChild(this.itemIcon);
         this.itemIcon.mouseChildren = this.itemIcon.mouseEnabled = false;
         this.buyBtn = new MButtonF();
         this.buyBtn.x = 532;
         this.buyBtn.y = 22;
         this.buyBtn.width = UIConfig.btn_width_two;
         addChild(this.buyBtn);
         _loc1_ = new LineHPicF();
         _loc1_.x = 0;
         _loc1_.y = 60;
         _loc1_.width = 592;
         _loc1_.height = 2;
         addChild(_loc1_);
         this.itemNameText = BaseUtil.getLabel("",UIConfig.UI_BLUE,true);
         this.setLabel(this.itemNameText,55,12,117,18);
         this.saleLabel = BaseUtil.getLabel(LangUtil.get("SALE_RONGYU_LABEL"),UIConfig.UI_GREEN,true);
         this.setLabel(this.saleLabel,55,30,43,18);
         this.salePriceText = BaseUtil.getLabel("",UIConfig.UI_WHITE,true);
         this.setLabel(this.salePriceText,90,30,48,18);
         this.iteminfoBox = new Box();
         this.iteminfoBox.x = 175;
         this.iteminfoBox.y = 0;
         this.iteminfoBox.setSize(355,58);
         addChild(this.iteminfoBox);
         this.itemInfo = new TextField();
         this.itemInfo.width = 350;
         this.itemInfo.height = 54;
         this.itemInfo.textColor = 16777215;
         this.itemInfo.filters = BaseUtil.getGlowFilter();
         this.itemInfo.mouseEnabled = this.itemInfo.selectable = false;
         this.itemInfo.wordWrap = this.itemInfo.multiline = true;
         this.iteminfoBox.addContentChild(this.itemInfo);
         this.buyBtn.text = LangUtil.get("RONGYU_DUIHUAN");
         this.buyBtn.enabled = false;
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.buyBtnClick,false,0,true);
      }
      
      private function getPriceTFWidth(param1:String) : int
      {
         var _loc2_:TextField = new TextField();
         _loc2_.autoSize = TextFieldAutoSize.LEFT;
         _loc2_.multiline = false;
         _loc2_.text = param1;
         return _loc2_.width + 3;
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function removeAllChild() : void
      {
         var _loc1_:* = undefined;
         this.removeData();
         while(numChildren > 0)
         {
            _loc1_ = removeChildAt(0);
            if(_loc1_)
            {
               _loc1_ = null;
            }
         }
      }
      
      override public function get height() : Number
      {
         return this._height;
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
      }
      
      protected function buyBtnClick(param1:Event) : void
      {
         API.client.requestMuyeBattle_requestPrize(int(this.data.itemId),1);
      }
      
      public function removeData() : void
      {
         if(Boolean(this.icon) && this.itemIcon.contains(this.icon))
         {
            this.itemIcon.removeChild(this.icon);
            this.icon = null;
         }
      }
      
      public function set listData(param1:ListData) : void
      {
         this._listData = param1;
      }
      
      override public function set height(param1:Number) : void
      {
         this._height = param1;
      }
      
      public function set data(param1:Object) : void
      {
         var _loc2_:String = null;
         this.removeData();
         this._data = param1;
         if(param1)
         {
            this._itemDatInfo = StringTool.getItemStringObject(param1.itemId);
            this.icon = PicTool.getItemPic(param1.itemId,PicTool.ICON);
            this.icon.x = this.icon.y = 3;
            this.itemIcon.addChild(this.icon);
            this.itemNameText.text = this._itemDatInfo.name;
            this.salePriceText.text = BaseUtil.formatNumber(param1.famePoint);
            this.salePriceText.width = this.getPriceTFWidth(this.salePriceText.text);
            _loc2_ = this._itemDatInfo ? "<textformat leading=\"2\"><font color=\"#00ff00\">" + this._itemDatInfo.detaildesc + "</font><br/><font color=\"#ffffff\">" + this._itemDatInfo.desc + "</font></textformat>" : "";
            this.itemInfo.htmlText = _loc2_;
            this.itemInfo.height = this.itemInfo.textHeight + 5;
            this.iteminfoBox.y = this.itemInfo.numLines > 3 ? 0 : this.height - this.itemInfo.height >> 1;
            this.iteminfoBox.invalidateLayout();
            this.buyBtn.enabled = true;
         }
      }
      
      public function get listData() : ListData
      {
         return this._listData;
      }
      
      public function setMouseState(param1:String) : void
      {
      }
   }
}

