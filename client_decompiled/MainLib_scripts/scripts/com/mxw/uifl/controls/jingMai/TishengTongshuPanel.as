package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import com.mxw.uifl.events.CharWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class TishengTongshuPanel extends MWindow
   {
      
      public static var ZIDONG_TYPE1:int = 1;
      
      public static var ZIDONG_TYPE2:int = 2;
      
      private var _zhufuzhi:int;
      
      private var cellItem:ItemWindowCell;
      
      private var startBtn:MButton3;
      
      private var zhufuBar:MBar;
      
      private var zidongBtn:MButton3;
      
      private var data:Object;
      
      private var itemCount:TextField;
      
      private var itemName:TextField;
      
      private var type:int;
      
      private var _line:Sprite;
      
      private var textFieldSay:TextField;
      
      private var background_2:Sprite;
      
      private var _isLoder:Boolean = false;
      
      private var tf:TextField;
      
      private var buyBtn:MButton3;
      
      private var zhufuzhiTf:TextField;
      
      private var _stage:int;
      
      public function TishengTongshuPanel()
      {
         super();
         this.createUI();
      }
      
      private function okFun(param1:Object) : void
      {
         TongshuSource.getInstance()._isZidong = true;
         this.type = ZIDONG_TYPE2;
         if(this.setStartBtnEnbled())
         {
            this.setZidongBtnText(ZIDONG_TYPE2);
         }
         this.requestXinLunyan();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         TongshuSource.getInstance()._isZidong = false;
         this.zidongBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         var _loc2_:CharWindowEvent = new CharWindowEvent(CharWindowEvent.STARTMOVE);
         _loc2_.stage = this._stage;
         EventManager.dispatchEvent(_loc2_);
      }
      
      public function updataItemCount() : void
      {
         var _loc1_:int = int(API.dataCenter.isBagExistItem(this.data.stageUp.needItemId));
         this.cellItem.setDataCount(_loc1_);
         this.cellItem.setFilters(this.setStartBtnEnbled());
      }
      
      private function setTextField() : void
      {
         this.itemCount.htmlText = CN.replaceString(LangUtil.get("TISHENG_TONGSHU_WINDOW_NOTICE_2"),StringTool.getItemString(this.data.stageUp.needItemId),this.data.stageUp.needItemCnt,this.data.stageUp.prob);
         this.tf.htmlText = CN.replaceString(LangUtil.get("TISHITONGSHU_PANEL_TISHI_TEXT"),this.data.stageUp.zhufu_min,this.data.stageUp.zhufu_max,this.data.stageUp.zhufu_max);
      }
      
      public function updateView(param1:int, param2:int) : void
      {
         this._stage = param1;
         this._zhufuzhi = param2;
         this.data = StringTool.getXielunyanFromType(param1 + 1);
         if(this._isLoder)
         {
            this.setItemIcon();
            this.setBarData();
            this.setTextField();
         }
      }
      
      private function createUI() : void
      {
         _isDrag = false;
         background = new Sprite();
         addChild(background);
         this.bgComplete();
      }
      
      private function setBarData() : void
      {
         this.zhufuBar.setData(this._zhufuzhi,this.data.stageUp.zhufu_show);
      }
      
      private function bgComplete(param1:Event = null) : void
      {
         this._isLoder = true;
         this.createUiElement();
         this.updateView(this._stage,this._zhufuzhi);
      }
      
      private function onClickStartBtn(param1:MouseEvent) : void
      {
         if(this.setStartBtnEnbled())
         {
            TongshuSource.getInstance()._isZidong = false;
            API.client.requestXieLunYan_StageUp();
         }
         else
         {
            API.ui.addNotice(CN.replaceString(LangUtil.get("CHONG_MAI_WINDOW_SORRY_WUPIN_BUGOU"),StringTool.getItemString(this.data.stageUp.needItemId)));
         }
      }
      
      override public function get height() : Number
      {
         return 146;
      }
      
      private function createUiElement() : void
      {
         background = new MYellow_background();
         background.width = 443;
         background.height = 146;
         addChild(background);
         this.background_2 = new MPane_background();
         this.background_2.x = background.x + 5;
         this.background_2.y = background.y + 5;
         this.background_2.width = background.width - 10;
         this.background_2.height = background.height - 10;
         addChild(this.background_2);
         closeBtn = new MWindowCloseBtnF();
         closeBtn.x = background.width - closeBtn.width - 6;
         closeBtn.y = 4;
         this.itemName = new TextField();
         this.setPositionTf(this.itemName,this.background_2.x + 10,this.background_2.y + 5,65,18,LangUtil.get("TISHENG_TONGSHU_WINDOW_XIELUNYAN_LINGFU"));
         this.cellItem = new ItemWindowCell();
         this.cellItem.x = this.background_2.x + 10;
         this.cellItem.y = this.background_2.y + 30;
         addChild(this.cellItem);
         this.buyBtn = new MButtonF();
         this.buyBtn.isScale9Grid = true;
         this.buyBtn.x = this.cellItem.x + 1;
         this.buyBtn.y = this.cellItem.y + this.cellItem.height + 2;
         this.buyBtn.text = CN.SHOP_BUY;
         this.buyBtn.addEventListener(MouseEvent.CLICK,this.onClickBuyBtn,false,0,true);
         addChild(this.buyBtn);
         var _loc1_:TextField = new TextField();
         this.setPositionTf(_loc1_,this.cellItem.x + this.cellItem.width + 5,this.background_2.y + 20,65,18,LangUtil.get("TISHENG_TONGSHU_WINDOW_TISHENG_ZHUFUZHI"));
         this.zhufuBar = new MBarExpF();
         this.setPositionBar(this.zhufuBar,_loc1_.x + _loc1_.width,_loc1_.y);
         this.tf = new TextField();
         this.tf.wordWrap = true;
         this.tf.multiline = true;
         this.tf.mouseEnabled = false;
         this.setPositionTf(this.tf,_loc1_.x,_loc1_.y + 18,225,36,"",16711680);
         this.zhufuzhiTf = new TextField();
         this.setPositionTf(this.zhufuzhiTf,_loc1_.x,_loc1_.y + 52,225,18,LangUtil.get("TISHENGTONGSHU_ZHUFUZHI"),16711680);
         this._line = new LineHPicF();
         this._line.x = this.cellItem.x + this.cellItem.width + 2;
         this._line.y = this.zhufuzhiTf.y + this.zhufuzhiTf.height;
         this._line.width = 214;
         addChild(this._line);
         this.textFieldSay = new TextField();
         this.textFieldSay.wordWrap = true;
         this.textFieldSay.multiline = true;
         this.textFieldSay.mouseEnabled = false;
         var _loc2_:String = LangUtil.get("TISHENG_TONGSHU_WINDOW_SAYTEXTFIELD");
         this.setPositionTf(this.textFieldSay,this.cellItem.x + this.cellItem.width + 5,this._line.y + this._line.height + 2,209,36,_loc2_);
         this.itemCount = new TextField();
         this.itemCount.wordWrap = true;
         this.itemCount.multiline = true;
         var _loc3_:String = "<font color=\"#ffffff\"><br/><font color=\"#ff0000\"></font><br/></font>";
         this.setPositionTf(this.itemCount,this.textFieldSay.x + this.textFieldSay.width + 20,this.background_2.y + 20,205,56,_loc3_);
         this.startBtn = new MButtonF();
         this.startBtn.isScale9Grid = true;
         this.startBtn.x = this.itemCount.x;
         this.startBtn.y = this.itemCount.y + this.itemCount.height + 2;
         this.startBtn.text = LangUtil.get("PETLAYERTAB_KAS_SHI_TI_SHI_BUTTON_NAME");
         this.startBtn.addEventListener(MouseEvent.CLICK,this.onClickStartBtn,false,0,true);
         addChild(this.startBtn);
         this.zidongBtn = new MButtonF();
         this.zidongBtn.isScale9Grid = true;
         this.zidongBtn.x = this.startBtn.x + this.startBtn.width + 4;
         this.zidongBtn.y = this.startBtn.y;
         this.zidongBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         this.zidongBtn.addEventListener(MouseEvent.CLICK,this.onClickZidongBtn,false,0,true);
         addChild(this.zidongBtn);
         this.type = ZIDONG_TYPE1;
         addChild(closeBtn);
         title = "";
      }
      
      private function setItemIcon() : void
      {
         var _loc1_:ItemData = ItemFactory.createSingleItem(this.data.stageUp.needItemId);
         this.cellItem.setCellValue(_loc1_);
         this.updataItemCount();
      }
      
      public function setZidongBtnText(param1:int) : void
      {
         this.type = param1;
         if(this.type == ZIDONG_TYPE1)
         {
            this.zidongBtn.text = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG");
         }
         else if(this.type == ZIDONG_TYPE2)
         {
            this.zidongBtn.text = LangUtil.get("ROUQUAN_STOP_TISHENG");
         }
      }
      
      private function onClickBuyBtn(param1:MouseEvent) : void
      {
         var _loc2_:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         _loc2_.id = this.data.stageUp.needItemId;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function onClickZidongBtn(param1:MouseEvent) : void
      {
         var _loc2_:String = null;
         if(this.type == ZIDONG_TYPE1)
         {
            if(this.setStartBtnEnbled())
            {
               _loc2_ = LangUtil.get("TISHENG_TONGSHU_WINDOW_ZIDONGTISHENG_SAY");
               FamillyPopUpWindow.popUpWindow(_loc2_,null,this.okFun,LangUtil.get("COMMON_OK"));
            }
            else
            {
               API.ui.addNotice(CN.replaceString(LangUtil.get("CHONG_MAI_WINDOW_SORRY_WUPIN_BUGOU"),StringTool.getItemString(this.data.stageUp.needItemId)));
            }
         }
         else
         {
            TongshuSource.getInstance()._isZidong = false;
            this.type = ZIDONG_TYPE1;
            this.setZidongBtnText(this.type);
         }
      }
      
      override public function get width() : Number
      {
         return 443;
      }
      
      public function setStartBtnEnbled() : Boolean
      {
         var _loc3_:int = 0;
         var _loc1_:int = int(API.dataCenter.isBagExistItem(this.data.stageUp.needItemId));
         var _loc2_:int = int(this.data.stageUp.needItemCnt);
         if(this.data.stageUp.hasOwnProperty("fakeItemId"))
         {
            _loc3_ = int(API.dataCenter.isBagExistItem(this.data.stageUp.fakeItemId));
         }
         if(_loc3_ > 0)
         {
            return true;
         }
         return _loc1_ < _loc2_ ? false : true;
      }
      
      private function setPositionBar(param1:MBar, param2:int, param3:int) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = 122;
         param1.setBarStartXToZero();
         param1.showTitle = false;
         param1.showPercent = false;
         addChild(param1);
      }
      
      public function requestXinLunyan() : void
      {
         if(this.setStartBtnEnbled())
         {
            API.client.requestXieLunYan_StageUp();
         }
         else
         {
            this.setZidongBtnText(ZIDONG_TYPE1);
            API.ui.addNotice(CN.replaceString(LangUtil.get("TISHENG_TONGSHU_WINDOW_NOTICE_1"),StringTool.getItemString(this.data.stageUp.needItemId),StringTool.getItemString(this.data.stageUp.needItemId)));
         }
      }
      
      private function setPositionTf(param1:TextField, param2:int, param3:int, param4:int, param5:int, param6:String = "", param7:uint = 16748800) : void
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         param1.filters = BaseUtil.getGlowFilter();
         param1.selectable = false;
         param1.htmlText = "<font color=\"#" + param7.toString(16) + "\">" + param6 + "</font>";
         addChild(param1);
      }
   }
}

