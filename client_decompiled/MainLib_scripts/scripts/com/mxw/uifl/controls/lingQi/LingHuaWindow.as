package com.mxw.uifl.controls.lingQi
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.IItem;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class LingHuaWindow extends UIWindow
   {
      
      private var lqManager:LingQiManager = LingQiManager.getInstance();
      
      private var lingHuaTf:TextArea2;
      
      private var lhShiCell:ItemCaiLiaoBox;
      
      private var lingHuaBtn:MButton3;
      
      public function LingHuaWindow()
      {
         super(520,345,true);
         this.lqManager.loadCfg();
      }
      
      private function initUI() : void
      {
         var _loc3_:Sprite = null;
         var _loc1_:Sprite = new MPane_background();
         _loc1_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc1_.height = 63;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(_loc1_);
         var _loc2_:TextArea2 = new TextArea2();
         _loc2_.hasGlow = true;
         _loc2_.leading = 4;
         _loc2_.setSize(_loc1_.width,_loc1_.height);
         _loc2_.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         _loc2_.htmlText = LangUtil.get("LINGHUA_WINDOW_DESC");
         _loc1_.addChild(_loc2_);
         _loc3_ = new MPane_background();
         _loc3_.width = _loc1_.width;
         _loc3_.height = 226;
         _loc3_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc3_.y = _loc1_.y + _loc1_.height + 1;
         addChild(_loc3_);
         this.lingHuaTf = new TextArea2();
         this.lingHuaTf.hasGlow = true;
         this.lingHuaTf.leading = 4;
         this.lingHuaTf.setSize(_loc3_.width - 150,_loc3_.height);
         this.lingHuaTf.setPosition(UIConfig.BORDER_GAP,10);
         this.lingHuaTf.htmlText = LangUtil.get("LINGHUA_WINDOW_Lable");
         _loc3_.addChild(this.lingHuaTf);
         this.lhShiCell = new ItemCaiLiaoBox(true);
         this.lhShiCell.setPosition(this.lingHuaTf.x + this.lingHuaTf.width,80);
         this.lhShiCell.width = 60;
         this.lhShiCell.label.text = "";
         _loc3_.addChild(this.lhShiCell);
         this.lingHuaBtn = new MButtonF();
         this.lingHuaBtn.width = UIConfig.btn_width_four;
         this.lingHuaBtn.text = LangUtil.get("LINGHUA_WINDOW_LINGHUA_BTN");
         this.lingHuaBtn.x = this.lhShiCell.x;
         this.lingHuaBtn.y = 175;
         _loc3_.addChild(this.lingHuaBtn);
         this.lingHuaBtn.addEventListener(MouseEvent.CLICK,this.lingHuaHandler);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         UIConfig.isEnableDrag = true;
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         this.lingHuaBtn.removeEventListener(MouseEvent.CLICK,this.lingHuaHandler);
         super.onCloseBtnClick(param1);
      }
      
      private function sendLingHuaCmd() : void
      {
         if(this.lqManager._itemId > 0 && this.lqManager._itemPos > 0)
         {
            this.lingHuaBtn.enabled = false;
            API.client.requestLingEquipLingHua(this.lqManager._itemId,this.lqManager._itemPos);
         }
      }
      
      private function validateItem() : void
      {
         var _loc1_:int = this.lqManager.lingHuaNeedInfo.lhShiCnt;
         var _loc2_:int = this.lqManager.lingHuaNeedInfo.lhShiId;
         if(_loc1_ <= 0)
         {
            return;
         }
         var _loc3_:int = int(API.dataCenter.isBagExistItem(_loc2_));
         this.lhShiCell.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc1_)
         {
            this.lhShiCell.applyGrayFilter();
         }
         else
         {
            this.lhShiCell.applyGrayFilter(false);
         }
      }
      
      override protected function onDatReady() : void
      {
         this.showInfo();
         this.validateItem();
      }
      
      private function lingHuaHandler(param1:MouseEvent) : void
      {
         var _loc2_:IItem = API.dataCenter.getItemBySlotFromList(API.dataCenter.commonItems,this.lqManager._itemPos);
         var _loc3_:ItemData = ItemFactory.IItem2ItemData(_loc2_);
         if(_loc3_)
         {
            if(_loc3_.hasOwnProperty("plusAttrList"))
            {
               if(_loc3_.plusAttrList.length <= 0)
               {
                  this.sendLingHuaCmd();
               }
            }
            else
            {
               this.sendLingHuaCmd();
            }
         }
      }
      
      public function setData(param1:Object) : void
      {
         if(param1)
         {
            UIConfig.isEnableDrag = false;
            this.lqManager._itemId = param1.itemId;
            this.lqManager._itemPos = param1.position;
         }
      }
      
      public function showInfo() : void
      {
         var _loc1_:int = this.lqManager.lingHuaNeedInfo.lhShiId;
         this.lhShiCell.itemCell.itemData = ItemFactory.createSingleItem(_loc1_);
         this.lhShiCell.label.text = StringTool.getItemString(_loc1_);
         var _loc2_:int = this.lqManager.lingHuaNeedInfo.lhShiCnt;
         this.lingHuaTf.htmlText = CN.replaceString(LangUtil.get("LINGHUA_WINDOW_Lable"),_loc2_);
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("LINGHUA_WINDOW_TITLE");
         _contentBg.width = 505;
         _contentBg.height = 300;
         this.initUI();
      }
   }
}

