package com.mxw.uifl.controls.stall
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoItem;
   import com.mxw.data.item.CocoPet;
   import com.mxw.data.stall.StallItemInfo;
   import com.mxw.game.client.PetDataManage;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.pet.SuiShenPet;
   import com.mxw.uifl.events.StallEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import fl.containers.ScrollPane;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class StallWindow extends UIWindow
   {
      
      public static var ISTABBTNMONEY:Boolean;
      
      private static const MAX_NUM:int = 10;
      
      private var _buyBtn:MButton3;
      
      private var _buyWindow:StallUpShelfWindow;
      
      private var _stallItems:Array = [];
      
      private var _upShelfMoneyWindow:UpShelfMoneyWindow;
      
      private var _listBg:DisplayObject;
      
      private var _playerName:String;
      
      private var _upShelfBtn:MButton3;
      
      private var _petListWindow:SuiShenPet;
      
      private var _charId:int;
      
      private var _stallMoneys:Array = [];
      
      private var _saleRecordBg:DisplayObject;
      
      private var _modifyBtn:MButton3;
      
      private var _input:MTextInput2;
      
      private var _stallName:String;
      
      private var _tabBar:TabButtonBar;
      
      private var _recordLabel:MLabel;
      
      private var _downShelfBtn:MButton3;
      
      private var _stallPets:Array = [];
      
      private var _logField:TextField;
      
      private var _list:List;
      
      private var _logPanel:ScrollPane;
      
      public function StallWindow()
      {
         super(277,437,true);
         dats = [];
      }
      
      private function showSimpleAlert() : void
      {
         var self:StallWindow = this;
         setTimeout(function():void
         {
            try
            {
               MDialog.showMessageDialog("摆摊时间：15:00-18:00",null,function():void
               {
                  if(self.parent)
                  {
                     self.parent.removeChild(self);
                  }
               });
            }
            catch(e:Error)
            {
               if(self.parent)
               {
                  self.parent.removeChild(self);
               }
            }
         },50);
      }
      
      private function downShelfHandler(param1:MouseEvent) : void
      {
         var _loc2_:StallEvent = null;
         if(this._list.selectedItem)
         {
            if(API.dataCenter.isPackgeFull())
            {
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
               return;
            }
            _loc2_ = new StallEvent(StallEvent.STALL_DOWN_SHELF);
            _loc2_.data = this._list.selectedItem.uid;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this._upShelfBtn.selected)
         {
            if(stage)
            {
               this.hideCursor();
            }
         }
         EventManager.removeEventListener(TradeWindowEvent.SHANGJIA_PET,this.selectedPetHandler);
         super.onCloseBtnClick(param1);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this._listBg = new MPane_background();
         this._listBg.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._listBg.height = 250;
         addChild(this._listBg);
         this._saleRecordBg = new MPane_background();
         this._saleRecordBg.width = this._listBg.width;
         this._saleRecordBg.height = 60;
         addChild(this._saleRecordBg);
         title = CN.STALL_WINDOW_TITLE;
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.buttonSize = [UIConfig.btn_width_six];
         this._tabBar.dataProvider = [CN.STALL_WINDOW_SALE_ITEM,CN.STALL_WINDOW_SALE_PET,LangUtil.get("STALL_WINDOW_SALE_MONEY")];
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         addChild(this._tabBar);
         this._list = new List();
         this._list.width = this._listBg.width - UIConfig.CONTENT_GAP * 2;
         this._list.height = this._listBg.height - 8;
         this._list.setStyle("cellRenderer",StallItemRenderer);
         this._list.rowHeight = 50;
         addChild(this._list);
         this._saleRecordBg.x = this._listBg.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._tabBar.x = this._saleRecordBg.x;
         this._list.x = this._listBg.x + UIConfig.CONTENT_GAP;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._listBg.y = this._tabBar.y + 20;
         this._list.y = this._listBg.y + 4;
         this._saleRecordBg.y = this._listBg.y + this._listBg.height + 28;
         this._logPanel = new ScrollPane();
         this._logField = new TextField();
         this._logPanel.x = this._list.x;
         this._logPanel.y = this._saleRecordBg.y + UIConfig.CONTENT_GAP;
         this._logPanel.width = this._list.width;
         this._logField.width = this._logPanel.width - 18;
         this._logPanel.height = this._saleRecordBg.height - UIConfig.CONTENT_GAP * 2;
         this._logField.height = 20;
         this._logField.wordWrap = true;
         this._logField.multiline = true;
         this._logField.selectable = false;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = 16750400;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         _loc1_.size = 12;
         this._logField.defaultTextFormat = _loc1_;
         addChild(this._logPanel);
         this._logPanel.source = this._logField;
         this._recordLabel = new MGlowLabel();
         this._recordLabel.adjustContent = false;
         this._recordLabel.width = 112;
         this._recordLabel.x = this._listBg.x + UIConfig.CONTENT_GAP;
         this._recordLabel.y = this._listBg.y + this._listBg.height + 2;
         this._recordLabel.text = CN.STALL_RECORD_LABEL;
         this._recordLabel.color = 16750400;
         addChild(this._recordLabel);
         this._upShelfBtn = new MButtonF();
         this._upShelfBtn.width = UIConfig.btn_width_four;
         this._upShelfBtn.text = CN.STALL_UP_SHELF_BUTTON_NAME;
         this._upShelfBtn.addEventListener(MouseEvent.CLICK,this.upShelfHandler,false,0,true);
         addChild(this._upShelfBtn);
         this._buyBtn = new MButtonF();
         this._buyBtn.width = UIConfig.btn_width_two;
         this._buyBtn.text = CN.SHOP_BUY;
         this._buyBtn.isDelay = true;
         this._buyBtn.addEventListener(MouseEvent.CLICK,this.buyHandler,false,0,true);
         addChild(this._buyBtn);
         this._downShelfBtn = new MButtonF();
         this._downShelfBtn.width = UIConfig.btn_width_four;
         this._downShelfBtn.isDelay = true;
         this._downShelfBtn.text = CN.STALL_DOWN_SHELF_BUTTON_NAME;
         this._downShelfBtn.addEventListener(MouseEvent.CLICK,this.downShelfHandler,false,0,true);
         addChild(this._downShelfBtn);
         this._upShelfBtn.y = this._buyBtn.y = this._downShelfBtn.y = this._recordLabel.y + 1;
         this._downShelfBtn.x = _contentBg.width - UIConfig.BORDER_GAP - this._downShelfBtn.width;
         this._buyBtn.x = _contentBg.width - UIConfig.BORDER_GAP - this._buyBtn.width;
         this._upShelfBtn.x = this._downShelfBtn.x - this._upShelfBtn.width - UIConfig.BORDER_GAP;
         this._upShelfBtn.visible = this._buyBtn.visible = this._downShelfBtn.visible = false;
         this._input = new MTextInput2();
         addChild(this._input);
         this._input.hasGlow = true;
         this._input.y = _height - UIConfig.CONTENT_GAP - this._input.height + 2;
         this._input.textField.maxChars = 15;
         this._modifyBtn = new MButtonF();
         this._modifyBtn.isDelay = true;
         this._modifyBtn.width = UIConfig.btn_width_two;
         this._modifyBtn.text = CN.STALL_MODIFY_BUTTON_NAME;
         this._modifyBtn.addEventListener(MouseEvent.CLICK,this.modifyHandler,false,0,true);
         addChild(this._modifyBtn);
         this._modifyBtn.y = this._input.y;
         this._tabBar.selectedIndex = 0;
      }
      
      private function selectedPetHandler(param1:TradeWindowEvent) : void
      {
         if(param1.myType != TradeWindowEvent.BAITAN_TYPE)
         {
            return;
         }
         var _loc2_:PetDataManage = PetDataManage.getInstance();
         var _loc3_:CocoPet = _loc2_.getPetData(param1.id);
         if(this._stallPets.length >= StallWindow.MAX_NUM)
         {
            API.ui.addNotice(CN.STALL_WINDOW_NOTICE_1);
            return;
         }
         this.showUpShelfWindow(_loc3_,StallUpShelfWindow.PET_UP_OPERATION);
      }
      
      public function downShelf(param1:int, param2:int) : void
      {
         var _loc5_:StallItemInfo = null;
         if(param1 != this._charId)
         {
            return;
         }
         var _loc3_:int = int(this._stallItems.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._stallItems[_loc4_] as StallItemInfo;
            if(param2 == _loc5_.uid)
            {
               this._stallItems.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
         _loc3_ = int(this._stallPets.length);
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._stallPets[_loc4_] as StallItemInfo;
            if(param2 == _loc5_.uid)
            {
               this._stallPets.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
         _loc3_ = int(this._stallMoneys.length);
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._stallMoneys[_loc4_] as StallItemInfo;
            if(param2 == _loc5_.uid)
            {
               this._stallMoneys.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
         this.selectedBtnHandler(null);
      }
      
      public function showUpShelfWindow(param1:Object, param2:int = 0) : void
      {
         if(param1)
         {
            if(param2 == StallUpShelfWindow.WUPING_UP_OPERATION)
            {
               if(this._stallItems.length >= StallWindow.MAX_NUM)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_1);
                  return;
               }
               if(!param1.canTrade)
               {
                  MDialog.showMessageDialog(CN.IS_NOT_ITEM_TRADE + "！",stage);
                  return;
               }
            }
            else if(param2 == StallUpShelfWindow.PET_UP_OPERATION)
            {
               if(this._stallPets.length >= StallWindow.MAX_NUM)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_1);
                  return;
               }
               if(CocoPet(param1).canTrade == 0)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_2);
                  return;
               }
               if(CocoPet(param1).status == CocoPet.STATUS_ATTACK)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_3);
                  return;
               }
               if(CocoPet(param1).status == CocoPet.STATUS_SUMMON)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_4);
                  return;
               }
               if(PetAddValue.getPetJieValue(CocoPet(param1).itemId) >= 6)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_5);
                  return;
               }
               if(CocoPet(param1).equips.length > 0)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_6);
                  return;
               }
            }
            if(!this._buyWindow)
            {
               this._buyWindow = new StallUpShelfWindow();
            }
            this._buyWindow.setData(param1,param2,this._playerName);
         }
      }
      
      private function modifyHandler(param1:MouseEvent) : void
      {
         var originalText:String = this._input.text;
         if(!originalText || originalText.length == 0)
         {
            API.ui.addNotice("请输入摊位名称！");
            return;
         }
         var textAfterSensitiveFilter:String = filterSensitiveWords(originalText);
         var filteredText:String = "";
         var i:int = 0;
         while(i < textAfterSensitiveFilter.length)
         {
            var charCode:int = int(textAfterSensitiveFilter.charCodeAt(i));
            if(isAllowedChar(charCode))
            {
               filteredText += textAfterSensitiveFilter.charAt(i);
            }
            i++;
         }
         if(filteredText.length == 0)
         {
            API.ui.addNotice("摊位名称不能只包含特殊字符！");
            return;
         }
         if(filteredText.length > 15)
         {
            API.ui.addNotice("摊位名称不能超过15个字符！");
            return;
         }
         var hadSensitiveWords:Boolean = textAfterSensitiveFilter != originalText;
         var hadSpecialChars:Boolean = filteredText != textAfterSensitiveFilter;
         if(hadSensitiveWords || hadSpecialChars)
         {
            this._input.text = filteredText;
            if(hadSensitiveWords && hadSpecialChars)
            {
               API.ui.addNotice("已自动移除敏感词和特殊字符");
            }
            else if(hadSensitiveWords)
            {
               API.ui.addNotice("已自动移除敏感词");
            }
            else if(hadSpecialChars)
            {
               API.ui.addNotice("已自动移除特殊字符和表情");
            }
            return;
         }
         var stallEvent:StallEvent = new StallEvent(StallEvent.STALL_MODIFY);
         stallEvent.data = filteredText;
         EventManager.dispatchEvent(stallEvent);
      }
      
      private function isAllowedChar(charCode:int) : Boolean
      {
         return charCode >= 32 && charCode <= 126 || charCode >= 19968 && charCode <= 40869 || charCode >= 65281 && charCode <= 65374 || charCode >= 12288 && charCode <= 12351;
      }
      
      private function filterSensitiveWords(text:String) : String
      {
         if(!text)
         {
            return "";
         }
         var result:String = text;
         var sensitiveWords:Array = ["系统","官方"];
         for each(var word in sensitiveWords)
         {
            var lowerText:String = result.toLowerCase();
            var lowerWord:String = word.toLowerCase();
            if(lowerText.indexOf(lowerWord) != -1)
            {
               var regex:RegExp = new RegExp(word,"gi");
               var replacement:String = "";
               var i:int = 0;
               while(i < word.length)
               {
                  replacement += "*";
                  i++;
               }
               result = result.replace(regex,replacement);
            }
         }
         return result;
      }
      
      public function hideCursor() : void
      {
         CursorManager.getInstance().hideCursorUI("UpShelfCursor");
         this._upShelfBtn.selected = false;
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
      }
      
      public function showView(param1:Boolean) : void
      {
         this._upShelfBtn.visible = this._downShelfBtn.visible = param1;
         this._buyBtn.visible = !param1;
         this._modifyBtn.visible = param1;
         if(param1)
         {
            this._input.enableInput = true;
            this._input.x = (_width - this._input.width - this._modifyBtn.width - UIConfig.CONTENT_GAP) / 2;
            this._modifyBtn.x = this._input.x + this._input.width + UIConfig.CONTENT_GAP;
            this.addLog(StallDataManager.getInstance().stallLogs);
         }
         else
         {
            this._input.enableInput = false;
            this._input.x = (_width - this._input.width) / 2;
         }
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         if(!isDatReady())
         {
            return;
         }
         switch(this._tabBar.selectedIndex)
         {
            case 0:
               ISTABBTNMONEY = false;
               if(this._petListWindow)
               {
                  API.ui.content.setDOShow2(this._petListWindow,false);
               }
               if(this._upShelfMoneyWindow)
               {
                  API.ui.content.setDOShow2(this._upShelfMoneyWindow,false);
               }
               EventManager.removeEventListener(TradeWindowEvent.SHANGJIA_PET,this.selectedPetHandler);
               this._downShelfBtn.enabled = this._stallItems.length > 0 ? true : false;
               this._upShelfBtn.text = CN.STALL_UP_SHELF_BUTTON_NAME;
               this._downShelfBtn.text = CN.STALL_DOWN_SHELF_BUTTON_NAME;
               this._list.dataProvider = new DataProvider(this._stallItems);
               break;
            case 1:
               ISTABBTNMONEY = false;
               if(this._upShelfMoneyWindow)
               {
                  API.ui.content.setDOShow2(this._upShelfMoneyWindow,false);
               }
               this.hideCursor();
               this._downShelfBtn.enabled = this._stallPets.length > 0 ? true : false;
               this._upShelfBtn.text = CN.TRADE_PET_LIST;
               this._downShelfBtn.text = CN.STALL_WINDOW_DOWN_SHELF_PET;
               this._list.dataProvider = new DataProvider(this._stallPets);
               break;
            case 2:
               ISTABBTNMONEY = true;
               if(this._petListWindow)
               {
                  API.ui.content.setDOShow2(this._petListWindow,false);
               }
               EventManager.removeEventListener(TradeWindowEvent.SHANGJIA_PET,this.selectedPetHandler);
               this.hideCursor();
               this._downShelfBtn.enabled = this._stallMoneys.length > 0 ? true : false;
               this._upShelfBtn.text = LangUtil.get("STALL_UP_SHELF_BUTTON_MONEY_NAME");
               this._downShelfBtn.text = LangUtil.get("STALL_DOWN_SHELF__MONEY_NAME");
               this._list.dataProvider = new DataProvider(this._stallMoneys);
         }
         this._list.selectedIndex = 0;
      }
      
      public function upShelf(param1:StallItemInfo) : void
      {
         if(param1)
         {
            this.addItem(param1);
            this.selectedBtnHandler(null);
         }
      }
      
      override protected function onDatReady() : void
      {
         this.selectedBtnHandler(null);
      }
      
      private function addItem(param1:StallItemInfo) : void
      {
         if(param1.type == CocoItem.MONEY_ITEM)
         {
            this._stallMoneys.push(param1);
         }
         else if(param1.type == CocoItem.PET)
         {
            this._stallPets.push(param1);
         }
         else
         {
            this._stallItems.push(param1);
         }
      }
      
      public function setStall(param1:int, param2:String, param3:String, param4:Array, param5:Array) : void
      {
         var _loc8_:StallItemInfo = null;
         this._charId = param1;
         this._stallName = param3;
         this._playerName = param2;
         this._input.text = param3;
         var _loc6_:int = int(param4.length);
         this._stallPets = [];
         this._stallItems = [];
         this._stallMoneys = [];
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_)
         {
            _loc8_ = param4[_loc7_];
            this.addItem(_loc8_);
            _loc7_++;
         }
         this.selectedBtnHandler(null);
      }
      
      public function addLog(param1:String) : void
      {
         this._logField.htmlText = param1;
         this._logField.height = this._logField.textHeight + 6;
         this._logPanel.update();
      }
      
      public function get isUpshelf() : Boolean
      {
         return this._upShelfBtn.selected;
      }
      
      public function updatePetData() : void
      {
         if(this._petListWindow)
         {
            this._petListWindow.setData();
         }
      }
      
      private function buyHandler(param1:MouseEvent) : void
      {
         if(this._list.selectedItem)
         {
            if(API.dataCenter.isPackgeFull())
            {
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_BAG_FULL);
               return;
            }
            this.showUpShelfWindow(this._list.selectedItem,StallUpShelfWindow.BUY_OPERATION);
         }
      }
      
      private function upShelfHandler(param1:MouseEvent) : void
      {
         if(this._tabBar.selectedIndex == 0)
         {
            if(this._upShelfBtn.selected)
            {
               this.hideCursor();
            }
            else
            {
               if(this._stallItems.length >= StallWindow.MAX_NUM)
               {
                  API.ui.addNotice(CN.STALL_WINDOW_NOTICE_1);
                  return;
               }
               CursorManager.getInstance().showCursorUI("UpShelfCursor");
               this._upShelfBtn.selected = true;
               UIConfig.isDropItem = true;
               UIConfig.dropValidateFun = this.showUpShelfWindow;
            }
         }
         else if(this._tabBar.selectedIndex == 1)
         {
            if(!this._petListWindow)
            {
               this._petListWindow = new SuiShenPet();
               this._petListWindow.myType = TradeWindowEvent.BAITAN_TYPE;
               this._petListWindow.isDestroy = false;
            }
            this._petListWindow.setData();
            API.ui.content.setDOShow2(this._petListWindow,true);
            if(this.x - this._petListWindow.width < 0)
            {
               this._petListWindow.x = this.x + width;
            }
            else
            {
               this._petListWindow.x = this.x - this._petListWindow.width;
            }
            this._petListWindow.y = this.y;
            EventManager.addEventListener(TradeWindowEvent.SHANGJIA_PET,this.selectedPetHandler);
         }
         else if(this._tabBar.selectedIndex == 2)
         {
            if(this._stallMoneys.length >= StallWindow.MAX_NUM)
            {
               API.ui.addNotice(CN.STALL_WINDOW_NOTICE_1);
               return;
            }
            if(!this._upShelfMoneyWindow)
            {
               this._upShelfMoneyWindow = new UpShelfMoneyWindow();
               this._upShelfMoneyWindow.isDestroy = false;
            }
            this._upShelfMoneyWindow.setData();
            API.ui.content.setDOShow2(this._upShelfMoneyWindow,true);
            if(this.x - this._upShelfMoneyWindow.width < 0)
            {
               this._upShelfMoneyWindow.x = this.x + width;
            }
            else
            {
               this._upShelfMoneyWindow.x = this.x - this._upShelfMoneyWindow.width;
            }
            this._upShelfMoneyWindow.y = this.y;
         }
      }
   }
}

