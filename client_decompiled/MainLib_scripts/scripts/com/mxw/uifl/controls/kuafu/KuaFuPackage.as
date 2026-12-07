package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.gameCommon.managers.CursorManager;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.LeafBorder;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class KuaFuPackage extends UIWindow
   {
      
      private var _goldField:FormItem2;
      
      private var _lingQuBtn:MButton3;
      
      private var _jingHuaField:FormItem2;
      
      private var _packageSkin:LeafBorder;
      
      private var _descField:TextArea2;
      
      private var _shengWangField:FormItem2;
      
      private var _nameField:FormItem2;
      
      private var _packageContainer:Sprite;
      
      private var _chunQuBtn:MButton3;
      
      private var _expField:FormItem2;
      
      private var _itemCells:Array;
      
      public function KuaFuPackage()
      {
         super(286,429,true);
      }
      
      private function drawCells() : void
      {
         var _loc2_:int = 0;
         var _loc3_:KuaFuCell = null;
         this._itemCells = new Array();
         var _loc1_:int = 0;
         while(_loc1_ < 5)
         {
            _loc2_ = 0;
            while(_loc2_ < 6)
            {
               _loc3_ = new KuaFuCell();
               _loc3_.x = _loc2_ * (_loc3_.width + 2);
               _loc3_.y = _loc1_ * (_loc3_.height + 2);
               _loc3_.position = _loc1_ * 6 + _loc2_ + 1;
               _loc3_.dropItemFun = this.dropItemToCell;
               this._itemCells.push(_loc3_);
               this._packageContainer.addChild(_loc3_);
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      public function validateItem(param1:ItemData) : Boolean
      {
         if(param1)
         {
            if(ItemType.isItemXiaoHao(param1.id) || ItemType.isItemABuffWuPin(param1.id) || ItemType.isItemAKuaFuTeShuWuPin(param1.id) || this.isBianShenJuanZhou(param1.id))
            {
               return true;
            }
            MDialog.showMessageDialog(LangUtil.get("KUAFU_PACKAGE_WINDOW_NOT_YAOPIN"),stage);
         }
         return false;
      }
      
      private function destroyAllCells() : void
      {
         var _loc3_:KuaFuCell = null;
         var _loc1_:int = this._itemCells ? int(this._itemCells.length) : 0;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._itemCells[_loc2_];
            _loc3_.itemData = null;
            _loc2_++;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         var _loc4_:SimpleItemCell = null;
         var _loc2_:int = this._itemCells ? int(this._itemCells.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._itemCells.shift();
            _loc4_.destroy();
            this._packageContainer.removeChild(_loc4_);
            _loc3_++;
         }
         this._itemCells = null;
         CursorManager.getInstance().hideCursorUI("ShopBuyCursorF");
         UIConfig.isDropItem = false;
         UIConfig.dropValidateFun = null;
         super.onCloseBtnClick(param1);
      }
      
      public function deletePackageOneCell(param1:int) : void
      {
         var _loc2_:KuaFuCell = this._itemCells[param1 - 1];
         if(_loc2_)
         {
            _loc2_.itemData = null;
         }
      }
      
      public function dropItemToCell(param1:ItemData, param2:KuaFuCell, param3:Boolean) : void
      {
         if(param3)
         {
            if(this.validateItem(param1) && param2.itemData == null)
            {
               API.client.requestWarBag_commonToWar(param1.position,param2.position);
            }
         }
         else
         {
            API.client.requestWarBag_moveInWar(param1.position,param2.position);
         }
      }
      
      public function onWarPanel_updateGainInfo(param1:int, param2:int, param3:int, param4:int) : void
      {
         this._expField.contentText = param1 + "";
         this._shengWangField.contentText = param2 + "";
         this._goldField.contentText = param3 + "";
         this._jingHuaField.contentText = param4 + "";
      }
      
      public function updateBattleName() : void
      {
         if(KuaFuManager.getInstance().battleChannel != -1)
         {
            this._nameField.contentText = LangUtil.get("KUAFU_SERVER_NAME") + KuaFuManager.getInstance().battleChannel;
         }
      }
      
      public function setCoolDownEffect(param1:int, param2:int, param3:int) : void
      {
         var _loc6_:KuaFuCell = null;
         var _loc4_:int = this._itemCells ? int(this._itemCells.length) : 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this._itemCells[_loc5_];
            if(Boolean(_loc6_.itemData) && _loc6_.itemData.id == param1)
            {
               _loc6_.showCoolDown(param2,param3);
            }
            _loc5_++;
         }
      }
      
      public function piLiangChunQuItem(param1:ItemData, param2:Boolean = true) : void
      {
         if(param2)
         {
            if(this.validateItem(param1))
            {
               API.client.requestWarBag_commonToWar(param1.position,0);
            }
         }
         else
         {
            API.client.requestWarBag_warToCommon(param1.position,0);
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         title = LangUtil.get("KUAFU_PACKAGE_WINDOW_TITLE");
         this._nameField = BaseUtil.getFormItem(LangUtil.get("KUAFU_PACKAGE_WINDOW_NAME_FIELD"),[UIConfig.UI_ORANGE,UIConfig.UI_ORANGE],[64,186],false);
         this._nameField.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._nameField.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(this._nameField);
         this._expField = BaseUtil.getFormItem(LangUtil.get("KUAFU_PACKAGE_WINDOW_EXP_FIELD"),[UIConfig.UI_ORANGE,UIConfig.UI_ORANGE],[64,186],false);
         this._expField.x = this._nameField.x;
         this._expField.y = this._nameField.y + this._nameField.height - 3;
         addChild(this._expField);
         this._shengWangField = BaseUtil.getFormItem(LangUtil.get("KUAFU_PACKAGE_WINDOW_SCROE_FIELD"),[UIConfig.UI_ORANGE,UIConfig.UI_ORANGE],[64,40],false);
         this._shengWangField.x = this._nameField.x;
         this._shengWangField.y = this._expField.y + this._expField.height - 3;
         addChild(this._shengWangField);
         this._jingHuaField = BaseUtil.getFormItem(LangUtil.get("KUAFU_PACKAGE_WINDOW_JINGHUA_FIELD"),[UIConfig.UI_ORANGE,UIConfig.UI_ORANGE],[64,78],false);
         this._jingHuaField.x = this._nameField.x + 120;
         this._jingHuaField.y = this._shengWangField.y;
         addChild(this._jingHuaField);
         this._goldField = BaseUtil.getFormItem(LangUtil.get("KUAFU_PACKAGE_WINDOW_GOLD_FIELD"),[UIConfig.UI_ORANGE,UIConfig.UI_ORANGE],[64,186],false);
         this._goldField.x = this._nameField.x;
         this._goldField.y = this._shengWangField.y + this._shengWangField.height - 3;
         addChild(this._goldField);
         _loc1_ = new LineHPicF();
         _loc1_.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         _loc1_.x = this._nameField.x;
         _loc1_.y = this._goldField.y + this._goldField.height + 2;
         addChild(_loc1_);
         this._packageSkin = new LeafBorder(30);
         this._packageSkin.setSize(_loc1_.width,_contentBg.height - 140);
         this._packageSkin.setPosition(this._nameField.x,_loc1_.y + 20);
         this._packageSkin.labelText = LangUtil.get("KUAFU_PACKAGE_WINDOW_TITLE");
         addChild(this._packageSkin);
         this._packageContainer = new Sprite();
         this._packageContainer.x = this._packageSkin.x + UIConfig.BORDER_GAP;
         this._packageContainer.y = this._packageSkin.y + 8;
         addChild(this._packageContainer);
         this._descField = new TextArea2(65280);
         this._descField.hasGlow = true;
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.width = _loc1_.width;
         this._descField.height = 38;
         this._descField.setPosition(this._nameField.x,this._packageSkin.y + this._packageSkin.height);
         addChild(this._descField);
         this._descField.text = LangUtil.get("KUAFU_PACKAGE_WINDOW_DESC");
         this._chunQuBtn = BaseUtil.getButton(LangUtil.get("SAVE_AND_TAKE_BATCH"));
         this._chunQuBtn.isScale9Grid = false;
         this._chunQuBtn.width = UIConfig.btn_width_four;
         this._chunQuBtn.x = 50;
         this._chunQuBtn.y = _height - this._chunQuBtn.height - UIConfig.BORDER_GAP;
         this._chunQuBtn.addEventListener(MouseEvent.CLICK,this.chunQuHandler);
         addChild(this._chunQuBtn);
         this._lingQuBtn = BaseUtil.getButton(LangUtil.get("KUAFU_JINGQU_SHOUYI"));
         this._lingQuBtn.isScale9Grid = false;
         this._lingQuBtn.width = UIConfig.btn_width_four;
         this._lingQuBtn.x = _width - this._lingQuBtn.width - 50;
         this._lingQuBtn.y = this._chunQuBtn.y;
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         addChild(this._lingQuBtn);
         this.drawCells();
      }
      
      private function drawAllCellImage() : void
      {
         var _loc4_:ItemData = null;
         var _loc5_:int = 0;
         var _loc6_:KuaFuCell = null;
         var _loc1_:Array = KuaFuManager.getInstance().itemList;
         var _loc2_:int = _loc1_ ? int(_loc1_.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _loc1_[_loc3_];
            _loc5_ = _loc4_.position;
            _loc6_ = this._itemCells[_loc5_ - 1];
            _loc6_.itemData = _loc4_;
            _loc3_++;
         }
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         this.drawAllCellImage();
         this.updateBattleName();
         this.onWarPanel_updateGainInfo(KuaFuManager.getInstance().battleExp,KuaFuManager.getInstance().jiFen,KuaFuManager.getInstance().battleGold,KuaFuManager.getInstance().battleJingHua);
      }
      
      private function chunQuHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         this._chunQuBtn.selected = !this._chunQuBtn.selected;
         if(this._chunQuBtn.selected)
         {
            API.ui.content.centerTwoWindow(UIConfig.KUA_FU_PACKAGE,UIConfig.ITEM_WINDOW2_F);
            CursorManager.getInstance().showCursorUI("ShopBuyCursorF");
            UIConfig.isDropItem = true;
            UIConfig.dropValidateFun = this.piLiangChunQuItem;
         }
         else
         {
            CursorManager.getInstance().hideCursorUI("ShopBuyCursorF");
            UIConfig.isDropItem = false;
            UIConfig.dropValidateFun = null;
         }
      }
      
      public function updatePackageAll() : void
      {
         this.destroyAllCells();
         this.drawAllCellImage();
      }
      
      private function isBianShenJuanZhou(param1:int) : Boolean
      {
         return String(param1).substr(0,5) == "15038" ? true : false;
      }
      
      public function updatePackageOneCell(param1:ItemData) : void
      {
         var _loc2_:KuaFuCell = this._itemCells[param1.position - 1];
         if(_loc2_)
         {
            _loc2_.itemData = param1;
         }
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.client.requestWarPanel_gainAll();
      }
   }
}

