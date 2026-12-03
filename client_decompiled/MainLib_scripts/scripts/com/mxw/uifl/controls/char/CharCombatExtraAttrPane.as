package com.mxw.uifl.controls.char
{
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class CharCombatExtraAttrPane extends Sprite
   {
      
      private static const PANE_WIDTH:int = 170;
      
      private static const TITLE_Y:int = 2;
      
      private static const LINE_Y:int = 20;
      
      private static const START_Y:int = 30;
      
      private static const ROW_GAP:int = 22;
      
      private static const LABEL_X:int = 12;
      
      private static const LABEL_WIDTH:int = 78;
      
      private static const VALUE_X:int = 86;
      
      private static const VALUE_WIDTH:int = 60;
      
      private static const ROW_BOTTOM_PADDING:int = 14;
      
      private var _bg:DisplayObject;
      
      private var _line:DisplayObject;
      
      private var _title:MLabel;
      
      private var _rows:Array;
      
      public function CharCombatExtraAttrPane()
      {
         super();
         this._bg = new MYellow_background();
         this._bg.width = PANE_WIDTH;
         this._bg.height = 110;
         addChild(this._bg);
         this._title = BaseUtil.getLabel2("其他属性",56);
         this._title.y = TITLE_Y;
         addChild(this._title);
         this._line = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdhLine",true).mcIgnoreLoading;
         this._line.width = PANE_WIDTH;
         this._line.x = 0;
         this._line.y = LINE_Y;
         addChild(this._line);
         this._rows = [];
         this.centerTitle();
      }
      
      public function setData(param1:Object) : void
      {
         var _loc2_:Array = [];
         var _loc3_:Array = this.collectSpecialAttrRows(param1);
         _loc2_.push({
            "label":"伤 害 减 免",
            "value":"+" + this.formatRate(Boolean(param1) ? param1.damageReduce : 0) + "%"
         });
         _loc2_.push({
            "label":"伤 害 反 弹",
            "value":"+" + this.formatRate(Boolean(param1) ? param1.damageReflect : 0) + "%"
         });
         _loc2_.push({
            "label":"无 视 防 御",
            "value":"+" + this.formatRate(Boolean(param1) ? param1.ignoreDef : 0) + "%"
         });
         _loc2_ = _loc2_.concat(_loc3_);
         this.drawRows(_loc2_);
      }
      
      public function setTitleText(param1:String) : void
      {
         this._title.text = param1;
         this.centerTitle();
      }
      
      private function createRow(param1:String, param2:int) : void
      {
         var _loc3_:MLabel = BaseUtil.getLabel2(param1,58);
         _loc3_.adjustContent = false;
         _loc3_.width = LABEL_WIDTH;
         _loc3_.x = LABEL_X;
         _loc3_.y = param2;
         addChild(_loc3_);
         var _loc4_:DisplayObject = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdvLine",true).mcIgnoreLoading;
         _loc4_.x = LABEL_X + LABEL_WIDTH;
         _loc4_.y = param2 + 2;
         _loc4_.width = 2;
         addChild(_loc4_);
         var _loc5_:MLabel = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         _loc5_.adjustContent = false;
         _loc5_.width = VALUE_WIDTH;
         _loc5_.x = VALUE_X;
         _loc5_.y = param2;
         _loc5_.color = UIConfig.UI_GREEN;
         addChild(_loc5_);
         this._rows.push([_loc3_,_loc4_,_loc5_]);
      }
      
      private function clearRows() : void
      {
         var _loc1_:Array = null;
         for each(_loc1_ in this._rows)
         {
            removeChild(_loc1_[0]);
            removeChild(_loc1_[1]);
            removeChild(_loc1_[2]);
         }
         this._rows = [];
      }
      
      private function drawRows(param1:Array) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = START_Y;
         this.clearRows();
         for each(_loc2_ in param1)
         {
            this.createRow(_loc2_.label,_loc3_);
            this._rows[this._rows.length - 1][2].text = _loc2_.value;
            _loc3_ += ROW_GAP;
         }
         this._bg.height = Math.max(110,_loc3_ - ROW_GAP + ROW_BOTTOM_PADDING);
      }
      
      private function centerTitle() : void
      {
         this._title.x = int((PANE_WIDTH - this._title.width) / 2);
      }
      
      private function collectSpecialAttrRows(param1:Object) : Array
      {
         var _loc2_:EqpData = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Array = this.getEquippedItems(param1);
         var _loc8_:Object = {
            "4":0,
            "5":0,
            "1":0,
            "2":0,
            "6":0,
            "7":0
         };
         var _loc9_:Array = [];
         for each(_loc2_ in _loc7_)
         {
            if(!(!_loc2_ || !_loc2_.specialAttrList))
            {
               _loc5_ = this.isTransformCard(_loc2_) ? 4 : 3;
               _loc6_ = 0;
               while(_loc6_ < _loc2_.specialAttrList.length && _loc6_ < _loc5_)
               {
                  _loc3_ = _loc2_.specialAttrList[_loc6_];
                  if(_loc3_ && _loc8_.hasOwnProperty(_loc3_.subAttrType) && Number(_loc3_.subArrtValue) > 0)
                  {
                     _loc8_[_loc3_.subAttrType] += int(_loc3_.subArrtValue);
                  }
                  _loc6_++;
               }
            }
         }
         for each(_loc4_ in [{
            "type":4,
            "label":"攻击加成"
         },{
            "type":5,
            "label":"防御加成"
         },{
            "type":1,
            "label":"生命加成"
         },{
            "type":2,
            "label":"查克拉加成"
         },{
            "type":6,
            "label":"暴击加成"
         },{
            "type":7,
            "label":"闪避加成"
         }])
         {
            if(int(_loc8_[_loc4_.type]) > 0)
            {
               _loc9_.push({
                  "label":_loc4_.label,
                  "value":"+" + this.formatRate(_loc8_[_loc4_.type]) + "%"
               });
            }
         }
         return _loc9_;
      }
      
      private function getEquippedItems(param1:Object) : Array
      {
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:Boolean = false;
         var _loc7_:Object = null;
         if(!param1 || !param1.hasOwnProperty("equippedItems") || !param1.equippedItems)
         {
            _loc2_ = [];
         }
         else if(param1.equippedItems is Array)
         {
            _loc2_ = (param1.equippedItems as Array).concat();
         }
         else
         {
            _loc2_ = ItemFactory.createInitEqpedItems(param1.equippedItems);
         }
         if(!(param1 && param1.petList))
         {
            return _loc2_;
         }
         _loc3_ = param1.petList as Array;
         if(!_loc3_)
         {
            return _loc2_;
         }
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_ && (_loc4_.status == 1 || _loc4_.position == 0) && _loc4_.equips)
            {
               for each(_loc5_ in _loc4_.equips)
               {
                  if(_loc5_)
                  {
                     _loc6_ = false;
                     for each(_loc7_ in _loc2_)
                     {
                        if(_loc7_ && _loc7_.position == _loc5_.position && _loc7_.id == _loc5_.itemId)
                        {
                           _loc6_ = true;
                           break;
                        }
                     }
                     if(!_loc6_)
                     {
                        _loc2_.push(ItemFactory.getEqpItemData(_loc5_ as CocoEquip));
                     }
                  }
               }
               break;
            }
         }
         return _loc2_;
      }
      
      private function isTransformCard(param1:EqpData) : Boolean
      {
         var _loc2_:int = int(param1.id / 10000);
         return _loc2_ == 121 || _loc2_ == 205;
      }
      
      private function formatRate(param1:*) : String
      {
         var _loc2_:Number = Number(param1);
         if(isNaN(_loc2_))
         {
            _loc2_ = 0;
         }
         return int(_loc2_) + "";
      }
   }
}

