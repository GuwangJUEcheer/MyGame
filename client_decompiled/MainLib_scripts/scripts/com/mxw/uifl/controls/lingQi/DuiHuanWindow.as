package com.mxw.uifl.controls.lingQi
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class DuiHuanWindow extends UIWindow
   {
      
      private var duiHuanBtn:MButton3;
      
      private var lqManager:LingQiManager = LingQiManager.getInstance();
      
      private var suiPianArr:Array;
      
      private var lingQiCell:ItemCaiLiaoBox;
      
      public function DuiHuanWindow()
      {
         super(420,250,true);
         this.lqManager.loadCfg();
      }
      
      override protected function createChildren() : void
      {
         title = LangUtil.get("EQUIPMENT_EQUIP_LINGQI");
         this.initUI();
      }
      
      private function initUI() : void
      {
         var _loc1_:Sprite = null;
         var _loc4_:uint = 0;
         var _loc5_:ItemCaiLiaoBox = null;
         _loc1_ = new MPane_background();
         _loc1_.width = _contentBg.width - 2 * UIConfig.BORDER_GAP;
         _loc1_.height = _contentBg.height - 9;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(_loc1_);
         this.lingQiCell = new ItemCaiLiaoBox(false);
         this.lingQiCell.setPosition(18,25 + UIConfig.BORDER_GAP);
         this.lingQiCell.label.text = "";
         this.lingQiCell.itemCell.nameField.text = LangUtil.get("EQUIPMENT_EQUIP_LINGQI");
         _loc1_.addChild(this.lingQiCell);
         var _loc2_:TextArea2 = new TextArea2();
         _loc2_.hasGlow = true;
         _loc2_.paddingH = 8;
         _loc2_.leading = 4;
         _loc2_.setSize(325,80);
         _loc2_.setPosition(60 + UIConfig.BORDER_GAP,20 + UIConfig.BORDER_GAP);
         _loc2_.htmlText = LangUtil.get("DUIHUAN_DESC");
         _loc1_.addChild(_loc2_);
         this.suiPianArr = [];
         var _loc3_:int = 50;
         _loc4_ = 0;
         while(_loc4_ < 6)
         {
            _loc5_ = new ItemCaiLiaoBox(false);
            _loc5_.width = 40;
            _loc5_.label.text = "";
            _loc5_.itemCell.nameField.text = LangUtil.get("DUIHUAN_SUIPIAN") + _loc4_;
            _loc5_.setPosition(_loc3_,90);
            _loc1_.addChild(_loc5_);
            _loc3_ += 50;
            this.suiPianArr.push(_loc5_);
            _loc4_++;
         }
         this.duiHuanBtn = new MButtonF();
         this.duiHuanBtn.width = UIConfig.btn_width_four;
         this.duiHuanBtn.text = LangUtil.get("EXCHANGE_SHOP_CELL_WINDOW_BTN_TEXT");
         this.duiHuanBtn.x = (_loc1_.width - this.duiHuanBtn.width) / 2;
         this.duiHuanBtn.y = _height - this.duiHuanBtn.height - UIConfig.BORDER_GAP;
         addChild(this.duiHuanBtn);
         this.duiHuanBtn.addEventListener(MouseEvent.CLICK,this.duiHuanHandler);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.duiHuanBtn.removeEventListener(MouseEvent.CLICK,this.duiHuanHandler);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.onItemDataChanged);
         super.onCloseBtnClick(param1);
      }
      
      private function validateItem() : void
      {
         var _loc3_:int = 0;
         var _loc1_:int = 1;
         if(_loc1_ <= 0)
         {
            return;
         }
         var _loc2_:uint = 0;
         while(_loc2_ < this.lqManager.suiPianArr.length)
         {
            _loc3_ = int(API.dataCenter.isBagExistItem(this.lqManager.suiPianArr[_loc2_]));
            this.suiPianArr[_loc2_].itemCell.label = _loc3_ + "";
            if(_loc3_ < _loc1_)
            {
               this.suiPianArr[_loc2_].applyGrayFilter();
            }
            else
            {
               this.suiPianArr[_loc2_].applyGrayFilter(false);
            }
            _loc2_++;
         }
      }
      
      override protected function onDatReady() : void
      {
         this.showInfo();
         this.validateItem();
      }
      
      private function canDuiHuan() : Boolean
      {
         var _loc3_:int = 0;
         var _loc1_:int = 1;
         var _loc2_:uint = 0;
         while(_loc2_ < this.lqManager.suiPianArr.length)
         {
            _loc3_ = int(API.dataCenter.isBagExistItem(this.lqManager.suiPianArr[_loc2_]));
            if(_loc3_ < _loc1_)
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function showInfo() : void
      {
         var _loc1_:int = 20100001;
         this.lingQiCell.itemCell.itemData = ItemFactory.createSingleItem(_loc1_);
         this.lingQiCell.label.text = "";
         var _loc2_:uint = 0;
         while(_loc2_ < this.lqManager.suiPianArr.length)
         {
            ItemCaiLiaoBox(this.suiPianArr[_loc2_]).itemCell.itemData = ItemFactory.createSingleItem(int(this.lqManager.suiPianArr[_loc2_]));
            ItemCaiLiaoBox(this.suiPianArr[_loc2_]).label.text = "";
            _loc2_++;
         }
      }
      
      private function duiHuanHandler(param1:MouseEvent) : void
      {
         if(this.canDuiHuan())
         {
            API.client.requestLingEquipHeCheng();
            API.ui.content.setDOShow(UIConfig.DUIHUAN_WINDOW,false);
         }
      }
      
      private function onItemDataChanged(param1:Event) : void
      {
         this.validateItem();
      }
   }
}

