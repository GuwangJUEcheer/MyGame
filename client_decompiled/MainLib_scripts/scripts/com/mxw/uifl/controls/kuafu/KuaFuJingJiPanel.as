package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.CharacterSimpleInfo;
   import com.mxw.data.paihang.PaiHangInfo;
   import com.mxw.data.party.PartyStatus;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.rank2.RankEquipPane2;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class KuaFuJingJiPanel extends Sprite
   {
      
      private var _lingQuBtn:MButton3;
      
      private var _shopBtn:MButton3;
      
      private var _data:Array;
      
      private var _packageBtn:MButton3;
      
      private var _equipPanel:RankEquipPane2;
      
      private var _startBattleBtn:MButton3;
      
      private var _descField:TextArea2;
      
      private var _selectedItem:PaiHangInfo;
      
      private var _viewCharId:int;
      
      private var _pageControler:PageComponent;
      
      private var _list:List;
      
      public function KuaFuJingJiPanel()
      {
         super();
         this.createChildren();
      }
      
      public function destroy() : void
      {
         this.removeEquipData();
      }
      
      public function setData(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:PaiHangInfo = null;
         if(param1)
         {
            this._data = param1;
            this._pageControler.reset(this._data.length,10);
            if(this._pageControler.currentPage == -1)
            {
               this._pageControler.currentPage = 1;
            }
            if(param1.length == 0)
            {
               this._pageControler.currentPage = 0;
            }
            this.updateList();
            this._list.selectedIndex = 0;
            CallaterManager.callater(this.callaterInitList);
            _loc2_ = int(param1.length);
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = param1[_loc3_];
               if(_loc4_.charId == API.dataCenter.stats.id && _loc3_ < 10)
               {
                  this._lingQuBtn.enabled = true;
                  this._descField.htmlText = CN.replaceString(LangUtil.get("KUAFU_JINGJI_RANK_DESC"),LangUtil.get("COMMON_SHANGBANG"),2);
                  return;
               }
               _loc3_++;
            }
         }
         this._descField.htmlText = CN.replaceString(LangUtil.get("KUAFU_JINGJI_RANK_DESC"),LangUtil.get("RANK_MY_RANK_NOT_ENOUGH"),0);
         this._lingQuBtn.enabled = false;
      }
      
      private function lingQuShouYiHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      private function seletedItem(param1:PaiHangInfo) : void
      {
         if(!this._selectedItem || this._selectedItem != param1)
         {
            API.client.requestCharSimpleInfo(param1.charId);
            this._viewCharId = param1.charId;
            this._selectedItem = param1;
            this.removeEquipData();
         }
      }
      
      private function openShopHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.KUA_FU_CASHSHOP_WINDOW);
      }
      
      public function updateLayout(param1:Number) : void
      {
         this._startBattleBtn.x = (param1 - this._startBattleBtn.width - this._shopBtn.width - this._packageBtn.width - 20) / 2;
         this._packageBtn.x = this._startBattleBtn.x + this._startBattleBtn.width + 10;
         this._shopBtn.x = this._packageBtn.x + this._packageBtn.width + 10;
      }
      
      private function updateList() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(Boolean(this._data) && this._pageControler.currentPage > 0)
         {
            _loc1_ = this._pageControler.pageItems * (this._pageControler.currentPage - 1);
            _loc2_ = _loc1_ + this._pageControler.pageItems;
            if(_loc2_ > this._data.length)
            {
               _loc2_ = int(this._data.length);
            }
            _loc3_ = this._data.slice(_loc1_,_loc2_);
            _loc4_ = int(_loc3_.length);
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               _loc3_[_loc5_].index = _loc1_ + _loc5_ + 1;
               _loc5_++;
            }
            this._list.dataProvider = new DataProvider(_loc3_);
         }
         else
         {
            this._list.dataProvider = new DataProvider();
         }
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_ZHONG_SE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y - 2);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y;
            addChild(_loc6_);
         }
      }
      
      private function createChildren() : void
      {
         var _loc2_:DisplayObject = null;
         var _loc4_:Point = null;
         var _loc7_:DisplayObject = null;
         this._equipPanel = new RankEquipPane2();
         var _loc1_:DisplayObject = new MPane_background();
         _loc1_.width = 245 + UIConfig.BORDER_GAP * 2;
         _loc1_.height = 326;
         _loc1_.x = UIConfig.BORDER_GAP;
         this._equipPanel.x = _loc1_.x + UIConfig.BORDER_GAP;
         this._equipPanel.y = _loc1_.y + UIConfig.BORDER_GAP;
         this._equipPanel.set3V3Title(0);
         addChild(_loc1_);
         addChild(this._equipPanel);
         _loc2_ = new LineHPicF();
         _loc2_.width = 245;
         _loc2_.x = _loc1_.x + UIConfig.BORDER_GAP;
         _loc2_.y = _loc1_.y + UIConfig.BORDER_GAP + 250 + 2;
         addChild(_loc2_);
         this._list = new List();
         var _loc3_:DisplayObject = new MPane_background();
         _loc3_.x = _loc1_.x + _loc1_.width + 2;
         _loc3_.y = this._equipPanel.y;
         _loc3_.width = 380;
         _loc3_.height = 238;
         addChild(_loc3_);
         this._list.x = _loc3_.x + UIConfig.BORDER_GAP;
         this._list.y = _loc3_.y + 24;
         this._list.width = _loc3_.width - UIConfig.BORDER_GAP * 2;
         this._list.height = 210;
         this._list.rowHeight = 21;
         this._list.setStyle("cellRenderer",KuaFuJingJiCell);
         addChild(this._list);
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.selectedItemHandler);
         _loc4_ = new Point();
         _loc4_.x = _loc3_.x;
         _loc4_.y = _loc3_.y + 4;
         var _loc5_:Number = 60;
         var _loc6_:Array = new Array();
         _loc6_.push(LangUtil.get("RANK_LIST_RANK_NAME"));
         _loc6_.push(LangUtil.get("RANK_LIST_NAME"));
         _loc6_.push(LangUtil.get("KUAFU_WEEK_JIFEN"));
         this.createListLable(_loc6_[0],_loc4_,_loc5_);
         _loc4_.x += _loc5_;
         _loc5_ = 166;
         this.createListLable(_loc6_[1],_loc4_,_loc5_);
         _loc4_.x += _loc5_;
         _loc5_ = 156;
         this.createListLable(_loc6_[2],_loc4_,_loc5_,false);
         _loc7_ = new LineHPicF();
         _loc7_.width = this._list.width;
         _loc7_.x = this._list.x;
         _loc7_.y = _loc4_.y + 18;
         addChild(_loc7_);
         this._pageControler = new PageComponent(0);
         this._pageControler.x = _loc3_.x + (_loc3_.width - this._pageControler.width) / 2;
         this._pageControler.y = _loc3_.y + _loc3_.height;
         addChild(this._pageControler);
         this._pageControler.addEventListener(PageEvent.SET_PAGE,this.pageChangedHandler);
         this._descField = new TextArea2(UIConfig.UI_GREEN);
         this._descField.paddingH = 0;
         this._descField.hasGlow = true;
         this._descField.setSize(_loc3_.width,80);
         this._descField.setPosition(_loc3_.x,this._pageControler.y + 16);
         this._descField.leading = 4;
         addChild(this._descField);
         this._lingQuBtn = BaseUtil.getButton(LangUtil.get("GUWAN_SHOUJI_LINGQU_AWARD"));
         this._lingQuBtn.isDelay = false;
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuJiangLiHandler);
         this._lingQuBtn.x = 580;
         this._lingQuBtn.y = this._pageControler.y + 2;
         this._lingQuBtn.enabled = false;
         addChild(this._lingQuBtn);
         this._packageBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_SHOUYIQUHUI_BUTTON_NAME"));
         this._packageBtn.isScale9Grid = false;
         this._packageBtn.width = 118;
         this._packageBtn.addEventListener(MouseEvent.CLICK,this.lingQuShouYiHandler);
         addChild(this._packageBtn);
         this._shopBtn = BaseUtil.getButton(LangUtil.get("KUAFUACTIVITY_SHENGWANG_BUTTON_NAME"));
         this._shopBtn.isScale9Grid = false;
         this._shopBtn.width = 82;
         this._shopBtn.addEventListener(MouseEvent.CLICK,this.openShopHandler);
         this._shopBtn.enabled = false;
         addChild(this._shopBtn);
         this._startBattleBtn = BaseUtil.getButton(LangUtil.get("KUAFU_JINGJI_STARTBTN_NAME"));
         this._startBattleBtn.isScale9Grid = false;
         this._startBattleBtn.width = UIConfig.btn_width_four;
         this._startBattleBtn.addEventListener(MouseEvent.CLICK,this.startBattleHandler);
         addChild(this._startBattleBtn);
         this._startBattleBtn.y = this._shopBtn.y = this._packageBtn.y = _loc1_.y + _loc1_.height + 8;
      }
      
      private function selectedItemHandler(param1:ListEvent) : void
      {
         this.seletedItem(param1.item as PaiHangInfo);
      }
      
      private function removeEquipData() : void
      {
         this._equipPanel.removeCharData();
         this._equipPanel.removeHunjieCellData();
         this._equipPanel.removeShenqiCellData();
         this._equipPanel.removeLingQiCellData();
      }
      
      public function setCharData(param1:CharacterSimpleInfo) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         if(Boolean(param1) && this._viewCharId == param1.cid)
         {
            _loc2_ = ItemFactory.createInitEqpedItems(param1.equippedItems);
            _loc3_ = ItemFactory.createInitShenQitems(param1.shenqiItems);
            _loc4_ = ItemFactory.createInitHunjietems(param1.ringItems);
            _loc5_ = ItemFactory.createInitLingQiItems(param1.lingQiItems);
            _loc6_ = {
               "id":param1.cid,
               "face":param1.face,
               "praiseCount":param1.chongBai,
               "biShiCount":param1.biShi,
               "equipItems":_loc2_,
               "petId":param1.petId
            };
            this._equipPanel.setCharEquipData(_loc6_);
            this._equipPanel.setHunjieData(_loc4_);
            this._equipPanel.setShenqiData(_loc3_);
            this._equipPanel.setLingQiData(_loc5_);
         }
      }
      
      private function pageChangedHandler(param1:PageEvent) : void
      {
         this.updateList();
      }
      
      private function lingQuJiangLiHandler(param1:MouseEvent) : void
      {
         API.client.requestWarPanel_gain3v3Award();
      }
      
      private function startBattleHandler(param1:MouseEvent) : void
      {
         var _loc2_:PartyStatus = API.dataCenter.partyStatus;
         if(Boolean(_loc2_) && _loc2_.leaderId == API.dataCenter.playerId)
         {
            if(Boolean(_loc2_.partyCharacters) && _loc2_.partyCharacters.length == 3)
            {
               API.client.requestWar3V3Panel_selectWar3V3Server();
            }
            else
            {
               API.ui.addNotice(LangUtil.get("KUAFU_JINGJI_RENSHU_ERROR"));
            }
         }
         else
         {
            API.ui.addNotice(LangUtil.get("KUAFU_JINGJI_NOT_DUIZHANG"));
         }
      }
      
      private function callaterInitList() : void
      {
         try
         {
            if(this._list.selectedItem)
            {
               this.seletedItem(this._list.selectedItem as PaiHangInfo);
            }
         }
         catch(e:Error)
         {
         }
      }
   }
}

