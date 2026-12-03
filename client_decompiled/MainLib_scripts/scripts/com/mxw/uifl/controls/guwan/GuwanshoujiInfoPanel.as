package com.mxw.uifl.controls.guwan
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   
   public class GuwanshoujiInfoPanel extends Sprite
   {
      
      public var isCommit:Boolean;
      
      private var _background2:Sprite;
      
      private var itemCellArr:Array;
      
      private var bar:MBar;
      
      private var packageItemCount:MLabel;
      
      private var cellArr:Array;
      
      private var premiumTf:MLabel;
      
      private var data:*;
      
      private var totalBar:int;
      
      private var _itemList:Array = [];
      
      private var _finish:Boolean;
      
      private var items:Array;
      
      private var _background:Sprite;
      
      private var title1:MLabel;
      
      private var title2:MLabel;
      
      private var title3:MLabel;
      
      private var barTf:MLabel;
      
      private var currentBar:int;
      
      private var cardItemName:MLabel;
      
      public function GuwanshoujiInfoPanel()
      {
         super();
         this.init();
      }
      
      private function setMLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function init() : void
      {
         this.newBackgruond();
         this.newMLabel();
         this.newItemCell();
         this.items = [];
         this.bar = new MBarExpF();
         this.bar.label.text = "";
         this.bar.width = 111;
         this.bar.x = 211;
         this.bar.y = 1;
         this.bar._isShowBar = false;
         this.bar.setBarStartXToZero();
         addChild(this.bar);
         this.initCell();
      }
      
      private function initCell() : void
      {
         var _loc1_:GuwanshoujiInfoPanelCell = null;
         this.cellArr = [];
         var _loc2_:int = 0;
         while(_loc2_ < 5)
         {
            _loc1_ = new GuwanshoujiInfoPanelCell();
            _loc1_.x = 17;
            _loc1_.y = _loc1_.height * _loc2_ + 6 * _loc2_ + 90;
            addChild(_loc1_);
            this.cellArr.push(_loc1_);
            _loc2_++;
         }
      }
      
      public function destory() : void
      {
         this.setTextFieldText(false);
         this.setItemCellData(false);
         this.currentBar = this.totalBar = 0;
         this.setBarData();
      }
      
      private function setBarData() : void
      {
         if(this._finish)
         {
            this.bar.setData(this.totalBar,this.totalBar);
         }
         else
         {
            this.bar.setData(this.currentBar,this.totalBar);
         }
      }
      
      private function newBackgruond() : void
      {
         var _loc1_:Sprite = null;
         this._background = new MPane_background();
         this._background.x = 0;
         this._background.y = 44;
         this._background.width = 330;
         this._background.height = 182;
         addChild(this._background);
         this._background2 = new MPane_background();
         this._background2.x = 0;
         this._background2.y = 230;
         this._background2.width = 330;
         this._background2.height = 94;
         addChild(this._background2);
         _loc1_ = new LineHPicF();
         _loc1_.x = 4;
         _loc1_.y = 82;
         _loc1_.width = 320;
         _loc1_.height = 2;
         addChild(_loc1_);
      }
      
      private function getCurCount(param1:Object) : int
      {
         var _loc2_:int = 0;
         while(_loc2_ < this._itemList.length)
         {
            if(this._itemList[_loc2_].itemId == param1.id)
            {
               return this._itemList[_loc2_].count;
            }
            _loc2_++;
         }
         return 0;
      }
      
      public function updateItemCellCount() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this.data)
         {
            _loc1_ = 0;
            while(_loc1_ < this.cellArr.length)
            {
               _loc2_ = int(API.dataCenter.isBagExistItem(this.data.items[_loc1_].id));
               if(_loc2_ > 0 || this.isCommit)
               {
                  this.isCommit = true;
               }
               else
               {
                  this.isCommit = false;
               }
               this.itemCellArr[_loc1_].setCount(_loc2_);
               _loc1_++;
            }
         }
      }
      
      private function newMLabel() : void
      {
         this.cardItemName = BaseUtil.getLabel("",UIConfig.UI_YELLOW);
         this.setMLabel(this.cardItemName,7,-2,138,18);
         this.barTf = BaseUtil.getLabel(CN.GUWAN_SHOUJI_BAR,UIConfig.UI_ORANGE);
         this.setMLabel(this.barTf,150,-2,65,18);
         this.premiumTf = BaseUtil.getLabel(CN.GUWAN_SHOUJI_BAR,UIConfig.UI_YELLOW);
         this.setMLabel(this.premiumTf,7,21,311,18);
         this.title1 = BaseUtil.getLabel(CN.GUWAN_SHOUJI_XUYAO_KAPIAN,UIConfig.UI_WHITE);
         this.setMLabel(this.title1,24,54,67,18);
         this.title2 = BaseUtil.getLabel(CN.GUWAN_SHOUJI_YITIJIAO,UIConfig.UI_WHITE);
         this.setMLabel(this.title2,109,54,103,18);
         this.title3 = BaseUtil.getLabel(CN.GUWAN_SHOUJI_DIAOLUO_BOSS,UIConfig.UI_WHITE);
         this.setMLabel(this.title3,235,54,67,18);
         this.packageItemCount = BaseUtil.getLabel(CN.GUWAN_SHOUJI_PACK_COUNT,UIConfig.UI_YELLOW);
         this.setMLabel(this.packageItemCount,10,238,93,18);
      }
      
      public function setNodeData(param1:int, param2:int, param3:Boolean, param4:Array) : void
      {
         var _loc6_:int = 0;
         var _loc5_:Object = StringTool.getCardObjFromLevelItem(param1,param2);
         this.data = _loc5_;
         this.currentBar = this.totalBar = 0;
         this._itemList = param4;
         this._finish = param3;
         _loc6_ = 0;
         while(_loc6_ < param4.length)
         {
            this.currentBar += param4[_loc6_].count;
            _loc6_++;
         }
         this.setItemCellData();
         this.setTextFieldText();
         this.setBarData();
      }
      
      private function newItemCell() : void
      {
         var _loc1_:KapianItemCell = null;
         this.itemCellArr = [];
         var _loc2_:int = 0;
         while(_loc2_ < 5)
         {
            _loc1_ = new KapianItemCell();
            _loc1_.x = _loc1_.width * _loc2_ + 9 + _loc2_ * 4;
            _loc1_.y = 269;
            addChild(_loc1_);
            this.itemCellArr.push(_loc1_);
            _loc2_++;
         }
      }
      
      private function setTextFieldText(param1:Boolean = true) : void
      {
         this.cardItemName.visible = param1;
         this.premiumTf.visible = param1;
         this.cardItemName.text = this.data.name;
         this.premiumTf.text = CN.replaceString(CN.GUWAN_SHOUJI_PREMIUM,this.data.gainAp);
      }
      
      private function setItemCellData(param1:Boolean = true) : void
      {
         var _loc2_:int = 0;
         var _loc3_:ItemData = null;
         var _loc4_:int = 0;
         this.isCommit = false;
         if(param1)
         {
            _loc2_ = 0;
            while(_loc2_ < this.cellArr.length)
            {
               GuwanshoujiInfoPanelCell(this.cellArr[_loc2_]).visible = param1;
               this.totalBar += this.data.items[_loc2_].count;
               if(this._finish)
               {
                  GuwanshoujiInfoPanelCell(this.cellArr[_loc2_]).setTextFieldData(this.data.items[_loc2_],this.data.items[_loc2_].count);
               }
               else
               {
                  GuwanshoujiInfoPanelCell(this.cellArr[_loc2_]).setTextFieldData(this.data.items[_loc2_],this.getCurCount(this.data.items[_loc2_]));
               }
               _loc3_ = ItemFactory.createSingleItem(this.data.items[_loc2_].id);
               this.itemCellArr[_loc2_].setCellValue(_loc3_);
               _loc4_ = int(API.dataCenter.isBagExistItem(this.data.items[_loc2_].id));
               if(_loc4_ > 0 || this.isCommit)
               {
                  this.isCommit = true;
               }
               else
               {
                  this.isCommit = false;
               }
               this.itemCellArr[_loc2_].setCount(_loc4_);
               _loc2_++;
            }
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < this.cellArr.length)
            {
               GuwanshoujiInfoPanelCell(this.cellArr[_loc2_]).visible = param1;
               this.itemCellArr[_loc2_].removeData();
               _loc2_++;
            }
         }
      }
   }
}

