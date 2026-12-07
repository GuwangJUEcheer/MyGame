package com.mxw.uifl.controls.renJu
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class RenJuKaiGuangWindow extends UIWindow
   {
      
      private var kaiGuangBtn:MButton3;
      
      private var renJuManager:RenJuManager = RenJuManager.getInstance();
      
      private var kaiGuangTf:TextArea2;
      
      private var kgChuiCell:ItemCaiLiaoBox;
      
      private var kgShiCell:ItemCaiLiaoBox;
      
      public function RenJuKaiGuangWindow()
      {
         super(520,345,true);
         this.renJuManager.loadCfg();
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("KAIGUANG_WINDOW_TITLE");
         _contentBg.width = 505;
         _contentBg.height = 300;
         this.initUI();
      }
      
      public function setData(param1:Object) : void
      {
         if(param1)
         {
            UIConfig.isEnableDrag = false;
            this.renJuManager._itemId = param1.itemId;
            this.renJuManager._itemPos = param1.position;
            if(isDatReady())
            {
               this.showInfo();
               this.validateItem();
            }
         }
      }
      
      public function showInfo() : void
      {
         var _loc1_:int = this.renJuManager.kaiGuangNeedInfo.kgChuiId;
         var _loc2_:int = this.renJuManager.kaiGuangNeedInfo.kgShiId;
         this.kgChuiCell.itemCell.itemData = ItemFactory.createSingleItem(_loc1_);
         this.kgChuiCell.label.text = StringTool.getItemString(_loc1_);
         this.kgShiCell.itemCell.itemData = ItemFactory.createSingleItem(_loc2_);
         this.kgShiCell.label.text = StringTool.getItemString(_loc2_);
         this.kaiGuangTf.htmlText = this.renJuManager.getLabelText();
      }
      
      public function handleKaiGuangResult(param1:int) : void
      {
         this.kaiGuangBtn.enabled = true;
         if(param1 == 1)
         {
            API.ui.content.setDOShow(UIConfig.RENJU_KAIGUANG_WINDOW,false);
         }
      }
      
      override protected function onDatReady() : void
      {
         this.showInfo();
         this.validateItem();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         UIConfig.isEnableDrag = true;
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         this.kaiGuangBtn.removeEventListener(MouseEvent.CLICK,this.kaiGuangHandler);
         super.onCloseBtnClick(param1);
      }
      
      private function initUI() : void
      {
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
         _loc2_.htmlText = this.renJuManager.getDescText();
         _loc1_.addChild(_loc2_);
         var _loc3_:Sprite = new MPane_background();
         _loc3_.width = _loc1_.width;
         _loc3_.height = 226;
         _loc3_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc3_.y = _loc1_.y + _loc1_.height + 1;
         addChild(_loc3_);
         this.kaiGuangTf = new TextArea2();
         this.kaiGuangTf.hasGlow = true;
         this.kaiGuangTf.leading = 4;
         this.kaiGuangTf.setSize(_loc3_.width - 150,_loc3_.height);
         this.kaiGuangTf.setPosition(UIConfig.BORDER_GAP,10);
         _loc3_.addChild(this.kaiGuangTf);
         this.kgChuiCell = new ItemCaiLiaoBox(false);
         this.kgChuiCell.setPosition(this.kaiGuangTf.x + this.kaiGuangTf.width - 10,80);
         this.kgChuiCell.width = 60;
         this.kgChuiCell.label.text = "";
         _loc3_.addChild(this.kgChuiCell);
         this.kgShiCell = new ItemCaiLiaoBox(true);
         this.kgShiCell.setPosition(this.kgChuiCell.x + this.kgChuiCell.width + 10,80);
         this.kgShiCell.width = 60;
         this.kgShiCell.label.text = "";
         _loc3_.addChild(this.kgShiCell);
         this.kaiGuangBtn = new MButtonF();
         this.kaiGuangBtn.width = UIConfig.btn_width_four;
         this.kaiGuangBtn.text = LangUtil.get("KAIGUANG_WINDOW_LINGHUA_BTN");
         this.kaiGuangBtn.x = this.kaiGuangTf.x + this.kaiGuangTf.width + 20;
         this.kaiGuangBtn.y = 175;
         _loc3_.addChild(this.kaiGuangBtn);
         this.kaiGuangBtn.addEventListener(MouseEvent.CLICK,this.kaiGuangHandler);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      private function validateItem() : void
      {
         var _loc1_:int = this.renJuManager.kaiGuangNeedInfo.kgChuiCnt;
         var _loc2_:int = this.renJuManager.kaiGuangNeedInfo.kgChuiId;
         var _loc3_:int = int(API.dataCenter.isBagExistItem(_loc2_));
         this.kgChuiCell.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc1_)
         {
            this.kgChuiCell.applyGrayFilter();
         }
         else
         {
            this.kgChuiCell.applyGrayFilter(false);
         }
         var _loc4_:int = this.renJuManager.kaiGuangNeedInfo.kgShiCnt;
         var _loc5_:int = this.renJuManager.kaiGuangNeedInfo.kgShiId;
         _loc3_ = int(API.dataCenter.isBagExistItem(_loc5_));
         this.kgShiCell.itemCell.label = _loc3_ + "";
         if(_loc3_ < _loc4_)
         {
            this.kgShiCell.applyGrayFilter();
         }
         else
         {
            this.kgShiCell.applyGrayFilter(false);
         }
      }
      
      private function kaiGuangHandler(param1:MouseEvent) : void
      {
         if(this.renJuManager._itemId > 0 && this.renJuManager._itemPos > 0)
         {
            this.kaiGuangBtn.enabled = false;
            API.client.requestRenJuKaiGuang(this.renJuManager._itemId,this.renJuManager._itemPos);
         }
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
   }
}

